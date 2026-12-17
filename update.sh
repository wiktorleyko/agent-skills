#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Error: working tree has uncommitted changes. Commit or stash them before updating." >&2
  exit 1
fi

CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [[ "$CURRENT_BRANCH" != "main" ]]; then
  echo "Error: run ./update.sh from 'main' (currently on '$CURRENT_BRANCH')." >&2
  exit 1
fi

if ! git show-ref --verify --quiet refs/heads/upstream; then
  git branch upstream main
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

git checkout -q upstream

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
    print(f"Fetching {name} ({branch})...")
    subprocess.run(
        ["git", "clone", "--depth", "1", "--branch", branch, url, dest],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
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

if [[ -n "$(git status --porcelain skills/)" ]]; then
  git add skills/
  git commit -q -m "Update upstream skills ($(date +%Y-%m-%d))"
  UPDATED=1
else
  UPDATED=0
fi

git checkout -q main

if [[ "$UPDATED" -eq 1 ]]; then
  echo ""
  echo "Merging upstream into main (keeping your custom edits)..."
  if ! git merge --no-edit upstream; then
    echo ""
    echo "Merge conflict detected — resolve conflicts in the listed files, then run:"
    echo "  git add . && git commit && ./sync.sh"
    exit 1
  fi
else
  echo "Already up to date with upstream."
fi

if [[ "${1:-}" == "--sync" ]]; then
  "$SCRIPT_DIR/sync.sh"
else
  echo "Run ./sync.sh (or ./update.sh --sync) to push updates to all local agents."
fi
