#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

python3 - "$SCRIPT_DIR" "$TMP_DIR" << 'PY'
import json, os, shutil, subprocess, sys

repo_dir, tmp_dir = sys.argv[1], sys.argv[2]
with open(os.path.join(repo_dir, "sources.json")) as f:
    cfg = json.load(f)

for src in cfg["sources"]:
    name = src["name"]
    url = src["repo"]
    branch = src.get("branch", "main")
    skills_dir = src.get("skills_dir", "skills")
    dest = os.path.join(tmp_dir, name.replace(" ", "_").replace("/", "_"))
    print(f"Updating {name} from {url} ({branch})...")
    subprocess.run(["git", "clone", "--depth", "1", "--branch", branch, url, dest], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for skill in src["skills"]:
        s_path = os.path.join(dest, skills_dir, skill)
        t_path = os.path.join(repo_dir, "skills", skill)
        if not os.path.isdir(s_path):
            print(f"  WARN: {skill} not found in {url}")
            continue
        if os.path.exists(t_path):
            shutil.rmtree(t_path)
        shutil.copytree(s_path, t_path)
        print(f"  OK: {skill}")
PY

cd "$SCRIPT_DIR"
echo ""
git status -s
if [[ "${1:-}" == "--sync" ]]; then
  "$SCRIPT_DIR/sync.sh"
else
  echo "Run ./sync.sh (or ./update.sh --sync) to push updates to all local agents."
fi
