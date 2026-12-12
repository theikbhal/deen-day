#!/usr/bin/env bash
# Creates a PUBLIC GitHub repo and pushes. Needs: gh installed.
set -euo pipefail
cd "$(dirname "$0")/.."
gh auth status >/dev/null 2>&1 || gh auth login
[ -d .git ] || git init -b main
git add -A
git commit -m "Deen Day: initial release" || true
if gh repo view deen-day >/dev/null 2>&1; then git push -u origin main
else gh repo create deen-day --public --source=. --remote=origin --push; fi
gh repo view --web || true
