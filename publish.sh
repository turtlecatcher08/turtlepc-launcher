#!/usr/bin/env bash
# Create GitHub repo (if needed) and push main. Requires: gh auth login
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

if ! gh auth status >/dev/null 2>&1; then
  echo "GitHub CLI not logged in. Run:"
  echo "  gh auth login --hostname github.com --git-protocol ssh --web"
  exit 1
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "Remote origin already set: $(git remote get-url origin)"
else
  gh repo create turtlepc-launcher \
    --public \
    --description "COSMIC dock launcher: searchable Sites + Terminal menus for Pop!_OS (wofi, Ghostty)" \
    --source=. \
    --remote=origin \
    --push
  echo "Created and pushed: https://github.com/turtlecatcher08/turtlepc-launcher"
  exit 0
fi

git push -u origin main
echo "Pushed: https://github.com/turtlecatcher08/turtlepc-launcher"
