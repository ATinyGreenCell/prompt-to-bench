#!/usr/bin/env python3
"""Tests for bench/ollama_openai_shim2.py against a fake OpenAI-compatible server (no model, no GPU, ~15 s).

    .venv/bin/python bench/test_shim.py

What must hold, because section 6.8's GPU rows went through this adapter:
  - a streamed reply arrives as Ollama NDJSON ending in a done line, with the sampling options, the thinking switch
    (each --think-off mode) and the API key forwarded, and the shim's own User-Agent (Cloudflare refuses urllib's);
  - a request with "stream": false gets ONE JSON object; `format` becomes response_format (schema or json_object);
  - an upstream stream that breaks, or ends without a finish reason, is NEVER passed on as a short reply: the client
    gets an error line (run_bench's own client raises StreamError) or HTTP 502;
  - HTTP 503 is retried before anything reaches the client; a 400 is answered at once;
  - when the client hangs up during a streamed reply, the upstream request is closed;
  - --grammar text is forwarded, and an empty grammar file is refused.
The frozen bench/ollama_openai_shim.py is not tested here: it must stay byte-identical (bench/smallmodels/PROTOCOL.md).
"""
from __future__ import annotations

import http.client
import http.server
import json
import os
import socket
import socketserver
import subprocess
import sys
import tempfile
import threading
import time
import unittest
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
SHIM = os.path.join(HERE, "ollama_openai_shim2.py")
KEY = "test-key-123"
SEEN: list[dict] = []
STATE = {"flaky": 0, "hangup_closed": False}


def free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


class Fake(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.0"

    def log_message(self, *a):
        pass

    def refuse(self) -> bool:
        if self.headers.get("Authorization") != f"Bearer {KEY}" or "Python-urllib" in self.headers.get("User-Agent", ""):
            self.send_response(403)
            self.end_headers()
            self.wfile.write(b"error code: 1010")
            return True
        return False

    def do_GET(self):
        if self.refuse():
            return
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps({"data": [{"id": "fake-model"}]}).encode())

    def do_POST(self):
        req = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)))
        SEEN.append({"req": req, "ua": self.headers.get("User-Agent", "")})
        if self.refuse():
            return
        last = req["messages"][-1]["content"]
        if "MODE:400" in last:
            self.send_response(400)
            self.end_headers()
            self.wfile.write(b'{"error": "bad schema"}')
            return
        if "MODE:flaky" in last and STATE["flaky"] < 1:
            STATE["flaky"] += 1
            self.send_response(503)
            self.end_headers()
            self.wfile.write(b"busy")
            return
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.end_headers()

        def ev(o):
            self.wfile.write(b"data: " + json.dumps(o).encode() + b"\n\n")
            self.wfile.flush()

        ev({"choices": [{"delta": {"role": "assistant"}, "finish_reason": None}]})
        if "MODE:reset" in last:
            ev({"choices": [{"delta": {"content": "```openscad\ncube(1"}, "finish_reason": None}]})
            return  # the connection closes mid-reply, with no finish reason
        if "MODE:nofinish" in last:
            ev({"choices": [{"delta": {"content": "cube(1);"}, "finish_reason": None}]})
            self.wfile.write(b"data: [DONE]\n\n")
            return
        if "MODE:long" in last:
            try:
                for i in range(2000):
                    ev({"choices": [{"delta": {"content": f"x{i} "}, "finish_reason": None}]})
                    time.sleep(0.002)
            except (BrokenPipeError, ConnectionResetError):
                STATE["hangup_closed"] = True
            return
        body = '{"ok": true}' if req.get("response_format") else "```openscad\ncube([10, 10, 10]);\n```"
        for i in range(0, len(body), 5):
            ev({"choices": [{"delta": {"content": body[i:i + 5]}, "finish_reason": None}]})
        ev({"choices": [{"delta": {}, "finish_reason": "stop"}]})
        ev({"choices": [], "usage": {"prompt_tokens": 100, "completion_tokens": 9}})
        self.wfile.write(b"data: [DONE]\n\n")


class Srv(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def start_shim(upstream, port, key, *extra):
    proc = subprocess.Popen([sys.executable, "-I", SHIM, "--upstream", upstream, "--key-file", key, "--port", str(port),
                             *extra], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(100):
        try:
            with urllib.request.urlopen(f"http://127.0.0.1:{port}/api/version", timeout=1):
                return proc
        except OSError:
            time.sleep(0.1)
    proc.kill()
    raise RuntimeError("shim did not start")


class ShimTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        up_port = free_port()
        cls.fake = Srv(("127.0.0.1", up_port), Fake)
        threading.Thread(target=cls.fake.serve_forever, daemon=True).start()
        cls.tmp = tempfile.TemporaryDirectory()
        cls.key, cls.gram = os.path.join(cls.tmp.name, "key"), os.path.join(cls.tmp.name, "g.gbnf")
        with open(cls.key, "w") as f:
            f.write(KEY + "\n")
        with open(cls.gram, "w") as f:
            f.write('root ::= "cube"')
        cls.upstream = f"http://127.0.0.1:{up_port}"
        cls.port = free_port()
        cls.proc = start_shim(cls.upstream, cls.port, cls.key, "--grammar", cls.gram)
        cls.url = f"http://127.0.0.1:{cls.port}"

    @classmethod
    def tearDownClass(cls):
        cls.proc.terminate()
        cls.proc.wait(10)
        cls.fake.shutdown()
        cls.fake.server_close()
        cls.tmp.cleanup()

    def post(self, content, url=None, **extra):
        body = {"model": "fake-model:latest", "messages": [{"role": "user", "content": content}], "think": False,
                "options": {"temperature": 0.2, "top_p": 0.95, "seed": 1000, "num_predict": 2048}, **extra}
        req = urllib.request.Request((url or self.url) + "/api/chat", data=json.dumps(body).encode(),
                                     headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.read()

    def lines(self, content, **extra):
        return [json.loads(x) for x in self.post(content, **extra).splitlines() if x.strip()]

    def test_tags_through_auth_and_user_agent(self):
        with urllib.request.urlopen(self.url + "/api/tags", timeout=10) as r:
            tags = json.load(r)
        self.assertEqual([m["name"] for m in tags["models"]], ["fake-model:latest"])

    def test_stream_forwards_options(self):
        lines = self.lines("write it")
        self.assertTrue(lines[-1]["done"])
        self.assertEqual(lines[-1]["eval_count"], 9)
        self.assertIn("cube([10, 10, 10])", "".join(x["message"]["content"] for x in lines))
        r = SEEN[-1]["req"]
        self.assertEqual((r["model"], r["temperature"], r["top_p"], r["seed"], r["max_tokens"]),
                         ("fake-model", 0.2, 0.95, 1000, 2048))
        self.assertEqual(r["chat_template_kwargs"], {"enable_thinking": False})
        self.assertEqual(r["grammar"], 'root ::= "cube"')
        self.assertNotIn("Python-urllib", SEEN[-1]["ua"])

    def test_think_off_modes(self):
        for mode, want in (("effort", {"reasoning_effort": "off"}),
                           ("both", {"enable_thinking": False, "reasoning_effort": "off"})):
            port = free_port()
            proc = start_shim(self.upstream, port, self.key, "--think-off", mode)
            try:
                self.post("write it", url=f"http://127.0.0.1:{port}")
                self.assertEqual(SEEN[-1]["req"]["chat_template_kwargs"], want)
            finally:
                proc.terminate()
                proc.wait(10)

    def test_not_streamed_with_schema_or_json(self):
        d = json.loads(self.post("extract", stream=False, format={"type": "object"}))
        self.assertTrue(d["done"])
        self.assertEqual(d["message"]["content"], '{"ok": true}')
        self.assertEqual(SEEN[-1]["req"]["response_format"]["type"], "json_schema")
        self.assertEqual(SEEN[-1]["req"]["response_format"]["json_schema"]["schema"], {"type": "object"})
        self.post("extract", stream=False, format="json")
        self.assertEqual(SEEN[-1]["req"]["response_format"], {"type": "json_object"})

    def test_broken_stream_is_an_error_not_a_short_reply(self):
        for mode in ("MODE:reset", "MODE:nofinish"):
            lines = self.lines(mode)
            self.assertIn("error", lines[-1], mode)
            self.assertFalse(any(x.get("done") for x in lines), mode)
            with self.assertRaises(urllib.error.HTTPError) as cm:
                self.post(mode, stream=False)
            self.assertEqual(cm.exception.code, 502, mode)
            cm.exception.close()

    def test_run_bench_client_raises_stream_error(self):
        # in a child process: importing run_bench installs a global urllib opener
        code = ("import os, sys; sys.path.insert(0, %r); import run_bench as rb\n"
                "o = rb.Ollama('fake-model', 0.2, 1000)\n"
                "try:\n"
                "    o._post({'model': 'fake-model', 'messages': [{'role': 'user', 'content': 'MODE:reset'}],"
                " 'stream': True, 'options': o.opts, 'think': False})\n"
                "except rb.StreamError:\n    print('STREAMERROR')\n") % HERE
        out = subprocess.run([sys.executable, "-I", "-c", code], capture_output=True, text=True, timeout=60,
                             env=dict(os.environ, OLLAMA_HOST=self.url))
        self.assertIn("STREAMERROR", out.stdout, out.stderr[-500:])

    def test_503_retried_400_answered(self):
        self.assertTrue(self.lines("MODE:flaky")[-1]["done"])
        with self.assertRaises(urllib.error.HTTPError) as cm:
            self.post("MODE:400")
        self.assertEqual(cm.exception.code, 400)
        cm.exception.close()

    def test_client_hangup_closes_upstream(self):
        c = http.client.HTTPConnection("127.0.0.1", self.port, timeout=10)
        c.request("POST", "/api/chat", body=json.dumps({"model": "fake-model", "stream": True, "think": False,
                                                        "messages": [{"role": "user", "content": "MODE:long"}]}),
                  headers={"Content-Type": "application/json"})
        r = c.getresponse()
        for _ in range(5):
            r.readline()
        r.close()  # the response holds the socket: closing only the connection would leave it open
        c.close()
        for _ in range(100):
            if STATE["hangup_closed"]:
                break
            time.sleep(0.05)
        self.assertTrue(STATE["hangup_closed"])

    def test_empty_grammar_refused(self):
        empty = os.path.join(self.tmp.name, "empty.gbnf")
        open(empty, "w").close()
        out = subprocess.run([sys.executable, "-I", SHIM, "--upstream", self.upstream, "--port", str(free_port()),
                              "--grammar", empty], capture_output=True, text=True, timeout=30)
        self.assertNotEqual(out.returncode, 0)
        self.assertIn("empty", out.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=2)
