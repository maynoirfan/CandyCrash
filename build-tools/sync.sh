#!/usr/bin/env bash
# Bootstrap only the intended public repository. Never force-push or publish APKs.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=maynoirfan/CandyCrash
remote="https://github.com/$repo.git"
[[ $(git status --porcelain) == "" ]] || { echo "Commit or isolate outstanding changes first"; exit 1; }
[[ $(gh api "repos/$repo" --jq .visibility) == public ]] || exit 1
git remote get-url origin >/dev/null 2>&1 || git remote add origin "$remote"
[[ $(git remote get-url --push origin) == "$remote" ]] || exit 1
git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push -u origin main
