#!/usr/bin/env python3
"""Print the ids of the paper's 16 tasks: tasks.yaml without the contributed ones (`extension: true`).
run_main_local.sh, run_lang.sh and `make bench-claude` name them, because run_bench.py runs every task by default."""
import os

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))

with open(os.path.join(HERE, "tasks.yaml"), encoding="utf-8") as fh:
    print(*(t["id"] for t in yaml.safe_load(fh) if not t.get("extension")))
