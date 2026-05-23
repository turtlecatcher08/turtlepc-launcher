#!/usr/bin/env bash
# Test every turtlepc-launcher.menu entry. Usage: ./turtlepc-launcher-test.sh [id|all]
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAUNCHER="$SCRIPT_DIR/turtlepc-launcher.sh"
MODE="${1:-all}"

pick_menu() {
  case "$MODE" in
    sites) echo "$SCRIPT_DIR/turtlepc-launcher-sites.menu" ;;
    term)  echo "$SCRIPT_DIR/turtlepc-launcher-term.menu" ;;
    all)   echo "" ;;
    *)     echo "$SCRIPT_DIR/turtlepc-launcher-${MODE}.menu" ;;
  esac
}

pass=0
fail=0
skip=0

test_id() {
  local id="$1"
  local kind payload
  IFS='|' read -r _ _ _ kind payload <<<"$(grep -E "^${id}\\|" "$MENU_FILE" | head -1)"
  echo -n "[$id] "

  case "$kind" in
    browser)
      if curl -sf -o /dev/null -m 2 "${payload%/}/" 2>/dev/null || curl -sf -m 2 "$payload" -o /dev/null 2>/dev/null; then
        echo "OK url reachable $payload"
        pass=$((pass + 1))
      else
        # Many UIs return non-200 on / — check TCP
        local hostport="${payload#http://}"
        hostport="${hostport%%/*}"
        local port="${hostport##*:}"
        if timeout 1 bash -c "echo >/dev/tcp/127.0.0.1/${port}" 2>/dev/null; then
          echo "OK port $port open (http may still work in browser)"
          pass=$((pass + 1))
        else
          echo "WARN service down $payload (browser entry will open empty page)"
          skip=$((skip + 1))
        fi
      fi
      ;;
    ghostty)
      if bash -n -c "$payload" 2>/tmp/turtlepc-err; then
        local cmd="${payload%% *}"
        if command -v "$cmd" >/dev/null 2>&1 || [[ -x "$cmd" ]]; then
          echo "OK ghostty cmd (syntax + binary): $payload"
          pass=$((pass + 1))
        else
          echo "WARN syntax ok but missing command: $cmd"
          skip=$((skip + 1))
        fi
      else
        echo "FAIL bash syntax: $(cat /tmp/turtlepc-err)"
        fail=$((fail + 1))
      fi
      ;;
    exec)
      local bin="${payload%% *}"
      if [[ -x "$bin" ]] || command -v "$bin" >/dev/null; then
        echo "OK exec binary exists"
        pass=$((pass + 1))
      else
        echo "FAIL missing: $bin"
        fail=$((fail + 1))
      fi
      ;;
    *)
      echo "FAIL unknown kind [$kind]"
      fail=$((fail + 1))
      ;;
  esac
}

run_menu_file() {
  MENU_FILE="$1"
  while IFS= read -r line; do
    line="${line%%#*}"
    [[ -z "${line// }" ]] && continue
    id="${line%%|*}"
    test_id "$id"
  done <"$MENU_FILE"
}

if [[ "$MODE" == "all" ]]; then
  echo "=== sites ==="
  run_menu_file "$SCRIPT_DIR/turtlepc-launcher-sites.menu"
  echo "=== term ==="
  run_menu_file "$SCRIPT_DIR/turtlepc-launcher-term.menu"
elif [[ -f "$(pick_menu)" ]]; then
  MENU_FILE="$(pick_menu)"
  run_menu_file "$MENU_FILE"
else
  MENU_FILE="$(pick_menu)"
  test_id "$MODE"
fi

echo ""
echo "Summary: $pass ok, $fail failed, $skip warn/down"
