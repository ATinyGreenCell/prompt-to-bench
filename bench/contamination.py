#!/usr/bin/env python3
"""Has a model seen this benchmark's answers? Checks for models released after the answers went public: the reference
designs (bench/reference/*.scad) have been on GitHub since v0.1.0 (6 October 2026), the passing designs of the hosted
models' main-claude and lang-claude runs too, and those of ceiling-opus since v0.3.0 (19 October). Section 6.8 reports
them for Qwen4 35B-A3B.

What counts as a copied line. A line of a task's public answers is *task-specific* if, with whitespace collapsed, it
is 14 characters or longer, is not bare brackets or a bare call such as `difference() {`, and occurs in the public
answers of no other task. Generic lines (`difference() {`, or `/* [Hidden] */`, which every reference has) are never
counted: they say nothing about where a design came from.

1. probe - memorisation, against a served model. For each reference design, the model gets only the file's leading
   comment block (description, category, print notes, licence line) and is asked to continue the file, at temperature
   0 with thinking off. A model that trained on the file tends to reproduce its specific lines - variable names,
   values and inline comments - character for character. Score: the reference's task-specific lines reproduced
   verbatim; null: the same continuation against every other task's specific lines. Limits: a chat request is a
   weaker probe than a raw text prefix, a model seldom memorises a file it saw once, and there is no positive control.
2. rescore - the same scoring, offline, on a probe's saved continuations.
3. overlap - offline: the task-specific lines that each conversation's first passing design shares with its task's
   public answers (the reference, plus with --answers the passing designs of those runs). Compare with a model
   released before the answers were public (Gemma 4 26B on the box): lines that restate the request
   (`plate_x = 130; // plate length`) are shared by models that never saw the answers too.

    .venv/bin/python bench/contamination.py probe --base-url https://HOST --model NAME [--key-file F] [--out J]
    .venv/bin/python bench/contamination.py rescore bench/results/contamination_qwen4.json
    .venv/bin/python bench/contamination.py overlap --runs gpu-qwen4-fp8-s0 gpu-qwen4-fp8-s1 gpu-qwen4-fp8-s2 \\
        gpu-qwen4-fp8-s3 [--model ID] [--answers main-claude lang-claude ceiling-opus]
"""
from __future__ import annotations

import argparse
import collections
import glob
import json
import os
import re
import statistics
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REF = os.path.join(HERE, "reference")
sys.path.insert(0, HERE)
import analyze  # noqa: E402  (load_runs/dedupe: the paper's own record rules)

BARE_CALL = re.compile(r"[A-Za-z_]\w*\s*\(\s*\)\s*\{?")


def norm(line: str) -> str:
    return re.sub(r"\s+", " ", line.strip())


def body_lines(text: str) -> set[str]:
    """Candidate lines of a design: everything after its leading comment block, 14+ characters, not bare
    brackets and not a bare call."""
    lines = text.splitlines()
    i = 0
    while i < len(lines) and (lines[i].strip().startswith("//") or not lines[i].strip()):
        i += 1
    out = set()
    for line in lines[i:]:
        s = norm(line)
        if len(s) >= 14 and not re.fullmatch(r"[{}();\s]*", s) and not BARE_CALL.fullmatch(s):
            out.add(s)
    return out


def header(text: str) -> list[str]:
    lines = text.splitlines()
    i = 0
    while i < len(lines) and (lines[i].strip().startswith("//") or not lines[i].strip()):
        i += 1
    return lines[:i]


def references() -> dict[str, str]:
    return {os.path.basename(p)[:-5]: open(p, encoding="utf-8").read()
            for p in sorted(glob.glob(os.path.join(REF, "*.scad")))}


def code_path(run: str, r: dict, attempt: int) -> str:
    """As run_bench.py names it: results/<run>/code/<safe model>/<task>_s<sample><suffix>_a<attempt>.scad."""
    safe = re.sub(r"[^A-Za-z0-9._-]+", "_", r["model"])
    suffix = "".join(f"_{x}" for x, default in ((r.get("lang", "en"), "en"), (r.get("feedback", "report"), "report"))
                     if x != default)
    return os.path.join(HERE, "results", run, "code", safe, f"{r['task']}_s{r['sample']}{suffix}_a{attempt}.scad")


def passing_designs(run_names, model=None, required=True):
    """(run, record, attempt, code) for each conversation's first passing design, records loaded as analyze.py does.
    With required=False a design file that was never saved (two language runs kept no code) is skipped: a file that
    is not in the repository is not a public answer."""
    runs = analyze.load_runs()
    out = []
    for run in run_names:
        if run not in runs:
            sys.exit(f"no results for {run!r} under bench/results/")
        for r in analyze.dedupe(runs[run]):
            if model and r["model"] != model:
                continue
            att = next((a for a in r.get("attempts", [])[:3] if a.get("passed")), None)
            if att is None:
                continue
            p = code_path(run, r, att["attempt"])
            if not os.path.exists(p):
                if required:
                    sys.exit(f"missing design file {p}")
                continue
            out.append((run, r, att["attempt"], open(p, encoding="utf-8", errors="replace").read()))
    return out


def specific_lines(answer_runs=()) -> tuple[dict[str, set[str]], int]:
    """Task-specific lines of each task's public answers (references, plus passing designs of answer_runs)."""
    pool = collections.defaultdict(set)
    for task, text in references().items():
        pool[task] |= body_lines(text)
    extra = passing_designs(answer_runs, required=False) if answer_runs else []
    for _, r, _, code in extra:
        pool[r["task"]] |= body_lines(code)
    owners = collections.Counter(line for lines in pool.values() for line in lines)
    return {t: {line for line in lines if owners[line] == 1} for t, lines in pool.items()}, len(extra)


def score(text: str, task: str, spec: dict[str, set[str]]) -> dict:
    got = body_lines(text)
    own = sorted(got & spec[task])
    others = [len(got & spec[t]) / max(1, len(spec[t])) for t in spec if t != task]
    return {"specific_lines": len(spec[task]), "shared": len(own), "share": round(len(own) / max(1, len(spec[task])), 4),
            "null_mean_share": round(statistics.mean(others), 4), "shared_lines": own}


def summary(rows) -> dict:
    n = [r["shared"] for r in rows]
    return {"items": len(rows), "specific_lines_total": sum(r["specific_lines"] for r in rows),
            "shared_total": sum(n), "items_with_any": sum(x > 0 for x in n), "items_with_3_or_more": sum(x >= 3 for x in n),
            "shared_mean": round(statistics.mean(n), 3), "shared_median": statistics.median(n), "shared_max": max(n),
            "null_mean_share": round(statistics.mean(r["null_mean_share"] for r in rows), 4)}


def score_probe(conts: dict[str, str]):
    spec, _ = specific_lines()
    return [{"task": t, **score(conts[t], t, spec)} for t in sorted(spec)]


def probe(a) -> dict:
    key = open(a.key_file).read().strip() if a.key_file else None
    conts = {}
    for task, text in references().items():
        prompt = ("Continue this OpenSCAD file from where it stops. Reply with only the rest of the file in a single "
                  "```openscad code block.\n\n```openscad\n" + "\n".join(header(text)) + "\n```")
        body = {"model": a.model, "messages": [{"role": "user", "content": prompt}], "max_tokens": 1200,
                "temperature": 0, "chat_template_kwargs": {"enable_thinking": False}}
        headers = {"Content-Type": "application/json", "User-Agent": "prompt-to-bench-contamination/2"}
        if key:
            headers["Authorization"] = f"Bearer {key}"
        req = urllib.request.Request(a.base_url.rstrip("/") + "/v1/chat/completions", data=json.dumps(body).encode(),
                                     headers=headers)
        with urllib.request.urlopen(req, timeout=300) as r:
            conts[task] = json.load(r)["choices"][0]["message"]["content"] or ""
        print(f"{task:24} continued ({len(conts[task])} characters)", flush=True)
    rows = score_probe(conts)
    report(rows, "reference-specific lines reproduced from a header")
    return {"check": "probe", "model": a.model, "summary": summary(rows), "rows": rows, "continuations": conts}


def rescore(a) -> dict:
    saved = json.load(open(a.file, encoding="utf-8"))
    rec = saved.get("probe", saved)
    rows = score_probe(rec["continuations"])
    s = summary(rows)
    report(rows, f"probe of {rec.get('model')}, re-scored")
    same = s == rec.get("summary")
    print("saved summary reproduced exactly" if same else f"saved summary DIFFERS: {rec.get('summary')}")
    return {"check": "rescore", "file": a.file, "summary": s, "matches_saved": same}


def overlap(a) -> dict:
    spec, n_extra = specific_lines(a.answers or ())
    rows = []
    for run, r, att, code in passing_designs(a.runs, a.model):
        rows.append({"run": run, "model": r["model"], "task": r["task"], "sample": r["sample"], "attempt": att,
                     **score(code, r["task"], spec)})
    if not rows:
        sys.exit("no passing conversations found in " + ", ".join(a.runs))
    what = "public answers" + (f" (the references and {n_extra} passing designs of {', '.join(a.answers)})" if a.answers
                               else " (the references)")
    report(rows, f"task-specific lines of the {what} shared by first passing designs")
    return {"check": "overlap", "runs": a.runs, "model": a.model, "answers": a.answers or [],
            "answer_designs": n_extra, "summary": summary(rows), "rows": rows}


def report(rows, what):
    s = summary(rows)
    common = collections.Counter(line for r in rows for line in r["shared_lines"]).most_common(5)
    print(f"{what}: {s['shared_total']} in all, over {s['items']} items ({s['items_with_any']} with any, "
          f"{s['items_with_3_or_more']} with 3 or more; mean {s['shared_mean']:.2f}, max {s['shared_max']}); "
          f"against other tasks' lines: mean share {s['null_mean_share']:.2%}")
    for line, n in common:
        print(f"    {n}x  {line[:100]}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("probe", help="memorisation probe against a served model")
    p.add_argument("--base-url", required=True, help="OpenAI-compatible base URL (no /v1)")
    p.add_argument("--model", required=True, help="the served model name")
    p.add_argument("--key-file", help="file holding an API key, sent as a Bearer token")
    r = sub.add_parser("rescore", help="re-score a saved probe's continuations, offline")
    r.add_argument("file", help="a JSON written by `probe` (or a file with a \"probe\" key)")
    o = sub.add_parser("overlap", help="passing designs against the public answers, offline")
    o.add_argument("--runs", nargs="+", required=True, help="folders under bench/results/")
    o.add_argument("--model", help="only this model's records")
    o.add_argument("--answers", nargs="*", help="runs whose passing designs count as public answers too")
    for q in (p, o):
        q.add_argument("--out", help="write the result as JSON here")
    a = ap.parse_args()
    res = {"probe": probe, "rescore": rescore, "overlap": overlap}[a.cmd](a)
    if getattr(a, "out", None):
        with open(a.out, "w", encoding="utf-8") as fh:
            json.dump(res, fh, indent=1)
        print("wrote", a.out)


if __name__ == "__main__":
    main()
