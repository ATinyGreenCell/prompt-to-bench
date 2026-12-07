#!/usr/bin/env python3
"""Print a RunPod create-pod body (REST v2 / the MCP's create-pod) that serves a model with a vendor vLLM image and
guards itself from boot - the GPU runs of section 6.8 (Qwen4 35B-A3B) and RUNBOOK B8.

guarded_pod_body.py (RUNBOOK B7) assumes a RunPod image: it keeps the image's ENTRYPOINT and ends by exec'ing
/start.sh (sshd, runpodctl). A vendor image such as vllm/vllm-openai:qwen4 has neither - its ENTRYPOINT is
`vllm serve` and it ships no runpodctl - so this body replaces the entrypoint with bash and keeps the rest of B7:

  1. A backstop that needs nothing downloaded: a sleeper that stops the pod at an ABSOLUTE deadline (DEADLINE_EPOCH,
     fixed when this body is built). A deadline relative to the container's start is not enough: RunPod restarts a
     container whose main process exits, which restarts any such clock, and model loading looks busy to the idle
     check, so a server that crashes on load could bill forever. With no runpodctl in the image the stop falls back
     to the GraphQL podStop mutation with the pod's own key, sent with python3, which a vLLM image always has.
  2. A boot counter: on the third boot of the same container the pod is stopped instead of starting the server again.
  3. curl and procps if missing (the guard's GraphQL stop and its busy-process check use them); not fatal.
  4. pod_idle_guard.sh from this repo, pinned to a commit and checked against its SHA-256, under the same 30 s
     supervisor loop as B7 (it stops the pod after IDLE_MIN idle minutes, or at MAX_HOURS of container age).
  5. exec vllm serve, with the model, code and tokenizer revisions pinned (with --trust-remote-code, an unpinned
     `main` runs whatever tokenizer code the repo holds on the day), an API key (the port goes out through RunPod's
     public proxy URL) and your vLLM flags.

The section 6.8 pod was created from an earlier version of this body: relative cap, no boot counter, no pins. It
never restarted, and the commit it loaded (4d35041) is the one pinned in RUNBOOK B8.

    python finetune/scripts/vllm_pod_body.py --name qwen4 --image vllm/vllm-openai:qwen4 \\
        --model Qwen/Qwen4-35B-A3B-FP8 --served qwen4-35b-a3b-fp8 --revision 4d35041fcd017a5608bd83bb65388757919d029c \\
        --gpu "NVIDIA RTX PRO 6000 Blackwell Server Edition" --min-cuda 13.2 --key-file KEY \\
        --vllm-arg=--trust-remote-code --vllm-arg=--max-model-len=131072 > /tmp/body.json
"""
from __future__ import annotations

import argparse
import json
import pathlib
import shlex
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import guarded_pod_body as gpb  # noqa: E402

BOOT = r"""L=/workspace/idle_guard.log; G=/usr/local/bin/pod_idle_guard.sh
mkdir -p /workspace /usr/local/bin
say(){ echo "$(date -u +%FT%TZ) boot: $*" | tee -a "$L"; }
NOW=$(date +%s)
if [ -n "${DEADLINE_EPOCH:-}" ] && [ "$DEADLINE_EPOCH" -gt 0 ] 2>/dev/null; then S=$((DEADLINE_EPOCH - NOW)); else
  S=$(awk -v h="${MAX_HOURS:-2.5}" 'BEGIN {h += 0; if (h <= 0) h = 2.5; printf "%d", h * 3600}'); fi
[ "$S" -lt 60 ] && S=60
cat > /usr/local/bin/pod_stop_now.py <<'PY'
import json, os, urllib.request
q = {"query": 'mutation { podStop(input: {podId: "%s"}) { id desiredStatus } }' % os.environ["RUNPOD_POD_ID"]}
r = urllib.request.Request("https://api.runpod.io/graphql", data=json.dumps(q).encode(),
                           headers={"Content-Type": "application/json", "User-Agent": "prompt-to-bench-pod/1",
                                    "Authorization": "Bearer " + os.environ.get("RUNPOD_API_KEY", "")})
out = urllib.request.urlopen(r, timeout=60).read().decode()
print(out[:300])
raise SystemExit(0 if "desiredStatus" in out else 1)
PY
# shellcheck disable=SC2016
(setsid nohup bash -c 'sleep "$1"; echo "$(date -u +%FT%TZ) backstop: deadline reached, stopping the pod"; for _ in 1 2 3 4 5 6 7 8 9 10; do timeout 60 runpodctl stop pod "$2" && exit 0; timeout 60 runpodctl pod stop "$2" && exit 0; timeout 90 python3 /usr/local/bin/pod_stop_now.py && exit 0; sleep 60; done' _ "$S" "${RUNPOD_POD_ID:-}" >> "$L" 2>&1 < /dev/null &)
say "backstop armed: stops the pod after ${S} s (absolute deadline ${DEADLINE_EPOCH:-none})"
B_N=$(( $(cat /workspace/.boots 2>/dev/null || echo 0) + 1 )); echo "$B_N" > /workspace/.boots
if [ "$B_N" -ge 3 ]; then
  say "boot $B_N of this container: the server keeps dying - stopping the pod instead of starting it again"
  for _ in 1 2 3 4 5; do timeout 60 runpodctl stop pod "${RUNPOD_POD_ID:-}" && break; timeout 90 python3 /usr/local/bin/pod_stop_now.py && break; sleep 30; done
  exec sleep infinity
fi
if ! command -v curl >/dev/null 2>&1 || ! command -v pgrep >/dev/null 2>&1; then
  (apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends curl procps ca-certificates) >> "$L" 2>&1 \
    || say "apt install failed; the guard keeps whatever stop paths exist"
fi
ok=0
for _ in 1 2 3 4 5 6; do
  rm -f "$G"
  curl -fsSL --max-time 20 "$GUARD_URL" -o "$G" 2>/dev/null \
    || python3 -c 'import sys, urllib.request; urllib.request.urlretrieve(sys.argv[1], sys.argv[2])' "$GUARD_URL" "$G" 2>/dev/null
  if [ -s "$G" ] && echo "$GUARD_SHA256  $G" | sha256sum -c --status -; then ok=1; break; fi
  sleep 10
done
if [ "$ok" = 1 ]; then
  # shellcheck disable=SC2016
  (setsid nohup bash -c 'while :; do bash "$1"; sleep 30; done' _ "$G" >> "$L" 2>&1 < /dev/null &)
  say "guard started: stops after ${IDLE_MIN:-?} idle min or at ${MAX_HOURS:-?} h"
else
  say "GUARD NOT STARTED (download or checksum failed); only the backstop applies: stop after ${S} s"
fi
say "exec vllm serve __MODEL__"
exec vllm serve __SERVE_ARGS__ --host 0.0.0.0 --port __PORT__ --api-key "$VLLM_API_KEY"
"""


def body(a) -> dict:
    commit, digest = gpb.pinned()
    key = pathlib.Path(a.key_file).read_text().strip()
    serve = [a.model, "--served-model-name", a.served]
    if a.revision:
        serve += ["--revision", a.revision, "--code-revision", a.revision, "--tokenizer-revision", a.revision]
    serve += a.vllm_arg
    boot = (BOOT.replace("__MODEL__", a.model).replace("__PORT__", str(a.port))
            .replace("__SERVE_ARGS__", " ".join(shlex.quote(x) for x in serve)))
    g = {"id": a.gpu, "count": 1, "minCudaVersion": a.min_cuda}
    if a.min_ram_per_gpu:
        g["minRamPerGpu"] = a.min_ram_per_gpu
    b = {"name": a.name, "image": a.image, "cloud": "SECURE", "gpu": g, "disk": a.disk, "ports": [f"{a.port}/http"],
         "entrypoint": ["bash", "-c"], "cmd": [boot],
         "env": {"GUARD_URL": f"https://raw.githubusercontent.com/{gpb.REPO}/{commit}/{gpb.PATH}",
                 "GUARD_SHA256": digest, "IDLE_MIN": str(a.idle_min), "MAX_HOURS": str(a.max_hours),
                 "DEADLINE_EPOCH": str(int(time.time() + a.max_hours * 3600)), "VLLM_API_KEY": key,
                 "VLLM_NO_USAGE_STATS": "1", "DO_NOT_TRACK": "1", "PYTHONUNBUFFERED": "1"}}
    dcs = [d.strip() for d in a.dc.split(",") if d.strip()]
    if dcs:
        b["dataCenterIds"] = dcs
    return b


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--name", required=True)
    ap.add_argument("--image", required=True, help="a vLLM image that runs the model, e.g. vllm/vllm-openai:qwen4")
    ap.add_argument("--model", required=True, help="Hugging Face repo id")
    ap.add_argument("--served", required=True, help="the name clients use (--served-model-name)")
    ap.add_argument("--revision", help="commit to pin for weights, code and tokenizer (strongly advised)")
    ap.add_argument("--gpu", required=True, help='catalog GPU id, e.g. "NVIDIA RTX PRO 6000 Blackwell Server Edition"')
    ap.add_argument("--min-cuda", required=True, help="the image's CUDA line (vllm/vllm-openai:qwen4 needs 13.2)")
    ap.add_argument("--min-ram-per-gpu", type=int, default=64, help="host RAM floor in GB (Qwen4's n-gram table "
                    "sits in pinned host memory)")
    ap.add_argument("--key-file", required=True, help="file holding the vLLM API key (keep it 0600)")
    ap.add_argument("--vllm-arg", action="append", default=[], help="one vLLM flag per use, e.g. --vllm-arg=--trust-remote-code")
    ap.add_argument("--port", type=int, default=8000)
    ap.add_argument("--disk", type=int, default=120)
    ap.add_argument("--idle-min", type=int, default=20)
    ap.add_argument("--max-hours", type=float, default=2.5)
    ap.add_argument("--dc", default="", help="preferred data centers, comma-separated")
    a = ap.parse_args()
    if not a.revision:
        print("warning: no --revision - with --trust-remote-code the repo's code is taken from main on the day",
              file=sys.stderr)
    b = body(a)
    stop = time.strftime("%Y-%m-%d %H:%M %Z", time.localtime(int(b["env"]["DEADLINE_EPOCH"])))
    print(f"note: the deadline is fixed now - a pod made from this body stops itself at {stop} at the latest, "
          "so create it soon; the body holds the API key, so keep it out of the repository", file=sys.stderr)
    print(json.dumps(b, indent=1))


if __name__ == "__main__":
    main()
