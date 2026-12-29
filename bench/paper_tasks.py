#!/usr/bin/env python3
"""Print the 16 published task IDs (excluding contributed extension tasks)."""
import os
import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
tasks = yaml.safe_load(open(os.path.join(HERE, "tasks.yaml"), encoding="utf-8"))
print(" ".join(t["id"] for t in tasks if not t.get("extension")))
