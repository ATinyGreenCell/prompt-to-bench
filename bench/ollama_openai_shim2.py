#!/usr/bin/env python3
"""Ollama-API front for an OpenAI-compatible server (vLLM on a rented GPU, llama-server): the hardened successor of
bench/ollama_openai_shim.py, which stays unchanged because the pre-registered grammar test froze it by hash
(bench/smallmodels/PROTOCOL.md). Section 6.8's Qwen4 runs went through this version.

run_bench.py speaks the Ollama API (/api/tags, streamed /api/chat, /api/generate to unload). This shim answers those
calls and forwards each chat turn to `<upstream>/v1/chat/completions` (always streamed), translating the reply back
into Ollama's NDJSON stream - or, for a request with "stream": false, into one Ollama JSON object. Mapping:

    options.temperature / top_p / seed   -> temperature / top_p / seed
    options.num_predict                  -> max_tokens
    think: false                         -> chat_template_kwargs.enable_thinking = false (Qwen3.x, Qwen4); with
                                            --think-off effort, chat_template_kwargs.reasoning_effort = "off" instead
                                            (the Qwen4 model card's template argument, not vLLM's top-level field),
                                            and both with --think-off both
    format: "json" | {JSON schema}       -> response_format json_object | json_schema (strict false), as the tiiny
                                            bridge maps it for the NPU box

Model names are listed with a ":latest" tag, as Ollama does; the tag is stripped before forwarding.

What is new against ollama_openai_shim.py:
  * An upstream failure is never passed off as a short reply. A stream that breaks, ends without a finish reason
    (with or without [DONE]) or carries an error event becomes an Ollama {"error": ...} line, on which run_bench
    raises StreamError and retries; a request that was not streamed gets HTTP 502.
  * HTTP 502/503/504 and network errors from upstream are retried (3 more tries, 3/8/20 s apart) before the client
    has been sent anything. Any other upstream error status is answered at once with HTTP 400 and its message.
  * A client that hangs up during a streamed reply (run_bench does once a code block is complete) closes the
    upstream request, so the server stops generating. A request that was not streamed is read to its end upstream
    even if its client has gone.
  * Every upstream call sends its own User-Agent: Cloudflare in front of RunPod's proxy URLs answers 403 ("error
    code: 1010") to urllib's default one. --key-file adds "Authorization: Bearer <key>" (vLLM's --api-key).
  * One audit line per request on stderr: streamed or not, format, tokens in and out, finish reason, seconds, error.
  * --grammar refuses an empty file (the frozen shim then silently sent no grammar).
  The Qwen4 runs used a copy of this file whose /api/version said 0.0.0-openai-shim-qwen4. It lacked --grammar, had
  another User-Agent and version string, and accepted [DONE] without a finish reason; vLLM always sent one (all 62
  completed printpaper replies ended with finish "stop").

With --grammar FILE (a GBNF grammar such as bench/smallmodels/grammar/openscad.gbnf), every forwarded request also
carries "grammar": <the file's text>, which llama-server applies to the whole reply (grammar-constrained decoding).
This is a llama.cpp field; vLLM does not read it.

    python bench/ollama_openai_shim2.py --upstream http://127.0.0.1:18000 --port 11500
    python bench/ollama_openai_shim2.py --upstream https://<pod>-8000.proxy.runpod.net --key-file KEYFILE --port 11500
    OLLAMA_HOST=http://127.0.0.1:11500 python bench/run_bench.py --run gpu-x --models <served-name> ...
"""
from __future__ import annotations

import argparse
import datetime
import http.client
import http.server
import json
import socketserver
import sys
import time
import urllib.error
import urllib.request

UPSTREAM = "http://127.0.0.1:8000"
AUTH: dict[str, str] = {}
# RunPod's proxy sits behind Cloudflare, which answers 403 "error code: 1010" to urllib's default
# "Python-urllib/3.x" User-Agent: always send our own.
BASE = {"User-Agent": "prompt-to-bench-shim/2"}
THINK_OFF = "enable_thinking"
GRAMMAR = None  # GBNF text sent as "grammar" with every request (--grammar), or None
RETRY_WAITS = (3, 8, 20)
RETRY_CODES = (502, 503, 504)


def upstream_models() -> list[str]:
    req = urllib.request.Request(f"{UPSTREAM}/v1/models", headers={**BASE, **AUTH})
    with urllib.request.urlopen(req, timeout=20) as r:
        return [m["id"] for m in json.load(r).get("data", [])]


def now_iso() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def audit(**kw) -> None:
    sys.stderr.write(time.strftime("%H:%M:%S") + " chat " + " ".join(f"{k}={v}" for k, v in kw.items()) + "\n")
    sys.stderr.flush()


class ClientGone(Exception):
    pass


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.0"  # streamed replies end when the connection closes

    def log_message(self, fmt, *args):  # one line per request on stderr
        sys.stderr.write("%s %s\n" % (time.strftime("%H:%M:%S"), fmt % args))

    def _json(self, code: int, obj) -> None:
        data = json.dumps(obj).encode()
        try:
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def _line(self, obj) -> None:
        try:
            self.wfile.write((json.dumps(obj) + "\n").encode())
            self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError) as e:
            raise ClientGone() from e

    def do_GET(self):
        if self.path.startswith("/api/tags"):
            try:
                names = upstream_models()
            except Exception as e:  # noqa: BLE001 - 5xx makes run_bench wait and retry
                return self._json(503, {"error": f"upstream not ready: {e}"})
            return self._json(200, {"models": [{"name": f"{n}:latest", "model": f"{n}:latest",
                                                "size": 0, "details": {}} for n in names]})
        if self.path in ("/", "/api/version"):
            return self._json(200, {"version": "0.0.0-openai-shim2"})
        self._json(404, {"error": "not found"})

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        try:
            body = json.loads(self.rfile.read(n) or b"{}")
        except json.JSONDecodeError as e:
            return self._json(400, {"error": f"bad request body: {e}"})
        if self.path == "/api/generate":  # run_bench's unload call (keep_alive 0): nothing to do
            return self._json(200, {"model": body.get("model"), "response": "", "done": True})
        if self.path == "/api/chat":
            return self.chat(body)
        self._json(404, {"error": "not found"})

    def _open_upstream(self, req: dict):
        """Open the streamed upstream request, retrying gateway errors and network failures."""
        data = json.dumps(req).encode()
        last = None
        for attempt in range(len(RETRY_WAITS) + 1):
            up = urllib.request.Request(f"{UPSTREAM}/v1/chat/completions", data=data,
                                        headers={"Content-Type": "application/json", **BASE, **AUTH})
            try:
                return urllib.request.urlopen(up, timeout=3600), None
            except urllib.error.HTTPError as e:
                msg = e.read().decode(errors="replace")[:500]
                last = (e.code, f"upstream HTTP {e.code}: {msg}")
                if e.code not in RETRY_CODES:
                    return None, last
            except (urllib.error.URLError, ConnectionError, TimeoutError, OSError, http.client.HTTPException) as e:
                last = (503, f"upstream unreachable: {e!r}")
            if attempt < len(RETRY_WAITS):
                time.sleep(RETRY_WAITS[attempt])
        return None, last

    def chat(self, body: dict) -> None:
        o = body.get("options") or {}
        model = str(body.get("model", "")).removesuffix(":latest")
        req = {"model": model, "messages": body.get("messages", []), "stream": True,
               "stream_options": {"include_usage": True},
               "max_tokens": int(o.get("num_predict") or 2048)}
        for k in ("temperature", "top_p", "seed"):
            if o.get(k) is not None:
                req[k] = o[k]
        if body.get("think") is False:
            kw = {}
            if THINK_OFF in ("enable_thinking", "both"):
                kw["enable_thinking"] = False
            if THINK_OFF in ("effort", "both"):
                kw["reasoning_effort"] = "off"
            req["chat_template_kwargs"] = kw
        fmt = body.get("format")
        if fmt == "json":
            req["response_format"] = {"type": "json_object"}
        elif isinstance(fmt, dict):
            req["response_format"] = {"type": "json_schema",
                                      "json_schema": {"name": "response", "schema": fmt, "strict": False}}
        if GRAMMAR:
            req["grammar"] = GRAMMAR
        streaming = body.get("stream", True) is not False
        t0 = time.time()
        resp, err = self._open_upstream(req)
        if resp is None:
            code, msg = err
            audit(stream=streaming, fmt=bool(fmt), status=code, s=f"{time.time() - t0:.1f}", error=repr(msg[:160]))
            return self._json(code if code >= 500 else 400, {"error": msg})
        t_first, n_out, usage, reason, parts, up_err = None, 0, {}, None, [], None
        try:
            if streaming:
                self.send_response(200)
                self.send_header("Content-Type", "application/x-ndjson")
                self.end_headers()
            with resp:
                while True:
                    try:
                        raw = resp.readline()
                    except (OSError, http.client.HTTPException, ValueError) as e:  # reset, timeout, IncompleteRead
                        up_err = f"upstream stream broke: {e!r}"
                        break
                    if not raw:
                        if reason is None:
                            up_err = "upstream stream ended before a finish_reason"
                        break
                    line = raw.decode(errors="replace").strip()
                    if not line.startswith("data:"):
                        continue
                    data = line[5:].strip()
                    if data == "[DONE]":
                        if reason is None:
                            up_err = "upstream stream ended ([DONE]) without a finish_reason"
                        break
                    try:
                        ev = json.loads(data)
                    except json.JSONDecodeError:
                        up_err = f"upstream sent a broken event: {data[:120]!r}"
                        break
                    if ev.get("error"):
                        up_err = f"upstream error event: {json.dumps(ev['error'])[:300]}"
                        break
                    if ev.get("usage"):
                        usage = ev["usage"]
                    for ch in ev.get("choices") or []:
                        reason = ch.get("finish_reason") or reason
                        piece = (ch.get("delta") or {}).get("content") or ""
                        if piece:
                            t_first = t_first or time.time()
                            n_out += 1
                            if streaming:
                                self._line({"model": body.get("model"), "done": False,
                                            "message": {"role": "assistant", "content": piece}})
                            else:
                                parts.append(piece)
                if up_err:
                    audit(stream=streaming, fmt=bool(fmt), status=502, s=f"{time.time() - t0:.1f}",
                          out=n_out, error=repr(up_err[:160]))
                    if streaming:
                        self._line({"error": up_err})
                    else:
                        self._json(502, {"error": up_err})
                    return
                end = time.time()
                final = {"model": body.get("model"), "created_at": now_iso(), "done": True,
                         "done_reason": reason or "stop",
                         "message": {"role": "assistant", "content": "" if streaming else "".join(parts)},
                         "eval_count": usage.get("completion_tokens", n_out),
                         "eval_duration": int((end - (t_first or end)) * 1e9),
                         "prompt_eval_count": usage.get("prompt_tokens"),
                         "prompt_eval_duration": int(((t_first or end) - t0) * 1e9),
                         "total_duration": int((end - t0) * 1e9),
                         "load_duration": 0}
                audit(stream=streaming, fmt=bool(fmt), status=200, s=f"{end - t0:.1f}",
                      prompt=usage.get("prompt_tokens"), out=usage.get("completion_tokens", n_out), finish=reason)
                if streaming:
                    self._line(final)
                else:
                    self._json(200, final)
        except ClientGone:  # run_bench stopped reading (code block complete, or looping): leaving `with` closes upstream
            audit(stream=streaming, fmt=bool(fmt), status="client-closed", s=f"{time.time() - t0:.1f}", out=n_out)


class Server(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def main() -> None:
    global UPSTREAM, THINK_OFF, GRAMMAR
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--upstream", default=UPSTREAM, help="OpenAI-compatible base URL (no /v1)")
    ap.add_argument("--key-file", help="file holding the upstream API key (sent as a Bearer token)")
    ap.add_argument("--think-off", choices=["enable_thinking", "effort", "both"], default="enable_thinking")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=11500)
    ap.add_argument("--grammar", metavar="FILE",
                    help="GBNF grammar sent as \"grammar\" with every request (llama-server only)")
    a = ap.parse_args()
    UPSTREAM, THINK_OFF = a.upstream.rstrip("/"), a.think_off
    if a.key_file:
        with open(a.key_file, encoding="utf-8") as f:
            AUTH["Authorization"] = "Bearer " + f.read().strip()
    if a.grammar:
        with open(a.grammar, encoding="utf-8") as f:
            GRAMMAR = f.read()
        if not GRAMMAR.strip():
            sys.exit(f"--grammar {a.grammar} is empty: refusing to run with no grammar")
    print(f"ollama-openai shim on http://{a.host}:{a.port} -> {UPSTREAM}"
          + (" (with API key)" if AUTH else "") + f", think-off via {THINK_OFF}"
          + (f", grammar {a.grammar} ({len(GRAMMAR)} chars)" if GRAMMAR else ""), flush=True)
    Server((a.host, a.port), Handler).serve_forever()


if __name__ == "__main__":
    main()
