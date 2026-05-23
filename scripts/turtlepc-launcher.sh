#!/usr/bin/env bash
# TurtlePC launcher — searchable menu for local sites or terminal commands.
# Usage: turtlepc-launcher.sh [sites|term]
set -euo pipefail
set +o braceexpand

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${TURTLEPC_LAUNCHER_MODE:-${1:-sites}}"
case "$MODE" in
  sites|term) ;;
  *)
    echo "Usage: turtlepc-launcher.sh {sites|term}" >&2
    exit 1
    ;;
esac

MENU_FILE="${TURTLEPC_LAUNCHER_MENU:-$SCRIPT_DIR/turtlepc-launcher-${MODE}.menu}"
CHROME="${TURTLEPC_BROWSER:-/usr/bin/google-chrome-stable}"
GHOSTTY="${TURTLEPC_TERMINAL:-/usr/bin/ghostty}"
GHOSTTY_COLS="${TURTLEPC_GHOSTTY_COLS:-122}"
GHOSTTY_ROWS="${TURTLEPC_GHOSTTY_ROWS:-25}"
WOFI_STYLE="${TURTLEPC_WOFI_STYLE:-$HOME/.config/wofi/style.css}"
LOG_FILE="${TURTLEPC_LAUNCHER_LOG:-$HOME/.local/state/turtlepc-launcher.log}"
LOG_TAG="turtlepc-launcher"
ID_SUFFIX=" :: "

if [[ "$MODE" == "sites" ]]; then
  LAUNCHER_NAME="TurtlePC Sites"
  WOFI_PROMPT="Search local sites…"
else
  LAUNCHER_NAME="TurtlePC Terminal"
  WOFI_PROMPT="Search commands…"
fi

log() {
  mkdir -p "$(dirname "$LOG_FILE")"
  printf '%s [%s] %s\n' "$(date -Iseconds)" "$MODE" "$*" >>"$LOG_FILE" 2>/dev/null || true
  logger -t "$LOG_TAG" "[$MODE] $*" 2>/dev/null || true
}

trim_line() {
  local line="$1"
  line="${line%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  printf '%s' "$line"
}

declare -A ENTRY_KIND ENTRY_PAYLOAD
declare -a MENU_LINES

kind_icon() {
  case "$1" in
    browser) printf '🌐' ;;
    ghostty) printf '⌨' ;;
    exec)    printf '▶' ;;
    *)       printf '•' ;;
  esac
}

load_menu() {
  local line id label where kind payload icon display
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="$(trim_line "$line")"
    [[ -z "$line" ]] && continue
    IFS='|' read -r id label where kind payload <<<"$line"
    [[ -z "$id" || -z "$kind" ]] && continue
    ENTRY_KIND[$id]="$kind"
    ENTRY_PAYLOAD[$id]="$payload"
    icon="$(kind_icon "$kind")"
    display="${icon}  ${label}  ·  ${where}${ID_SUFFIX}${id}"
    MENU_LINES+=("$display")
  done <"$MENU_FILE"
}

run_entry() {
  local id="$1"
  local kind="${ENTRY_KIND[$id]:-}"
  local payload="${ENTRY_PAYLOAD[$id]:-}"
  if [[ -z "$kind" || -z "$payload" ]]; then
    log "ERROR unknown id=$id"
    zenity --error --text="Unknown menu id: $id" 2>/dev/null || true
    return 1
  fi
  log "run id=$id kind=$kind payload=$payload"

  case "$kind" in
    browser) run_browser "$payload" ;;
    ghostty) run_ghostty "$payload" ;;
    exec)    run_exec "$payload" ;;
    *)
      zenity --error --text="Unknown kind: $kind" 2>/dev/null || true
      return 1
      ;;
  esac
}

run_browser() {
  local url="$1"
  if [[ -x "$CHROME" ]]; then
    exec "$CHROME" --new-window --app="$url"
  fi
  exec xdg-open "$url"
}

run_ghostty() {
  local cmd="$1"
  local wrapper="set +e; ${cmd}; echo; echo '--- press Ctrl+D or type exit to close ---'; exec bash"
  if [[ ! -x "$GHOSTTY" ]]; then
    exec cosmic-term -e bash -lc "$wrapper"
  fi
  exec "$GHOSTTY" \
    --window-width="$GHOSTTY_COLS" \
    --window-height="$GHOSTTY_ROWS" \
    -e bash -lc "$wrapper"
}

run_exec() {
  local payload="$1"
  if [[ "$payload" == *://* ]]; then
    run_browser "$payload"
    return
  fi
  if [[ -x "${payload%% *}" ]]; then
    exec bash -lc "$payload"
  fi
  exec bash -lc "$payload"
}

pick_with_wofi() {
  local wofi_args=(
    --dmenu
    --insensitive
    --prompt "$WOFI_PROMPT"
    --width 720
    --height 420
    --lines 14
    --location center
  )
  [[ -f "$WOFI_STYLE" ]] && wofi_args+=(--style "$WOFI_STYLE")
  local choice
  choice="$(printf '%s\n' "${MENU_LINES[@]}" | wofi "${wofi_args[@]}" 2>/dev/null || true)"
  [[ -z "$choice" ]] && return 1
  log "wofi choice=[$choice]"
  if [[ "$choice" == *"${ID_SUFFIX}"* ]]; then
    echo "${choice##*${ID_SUFFIX}}"
    return 0
  fi
  local line
  for line in "${MENU_LINES[@]}"; do
    if [[ "$line" == "$choice" ]] && [[ "$line" == *"${ID_SUFFIX}"* ]]; then
      echo "${line##*${ID_SUFFIX}}"
      return 0
    fi
  done
  return 1
}

pick_with_zenity() {
  declare -A LABEL_TO_ID=()
  local zenity_args=(--list --title="$LAUNCHER_NAME" --text="Select what to run" --width=600 --height=440)
  zenity_args+=(--column="Action" --column="Runs in")
  local line id label where kind payload
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="$(trim_line "$line")"
    [[ -z "$line" ]] && continue
    IFS='|' read -r id label where kind payload <<<"$line"
    [[ -z "$id" ]] && continue
    LABEL_TO_ID["$label"]="$id"
    zenity_args+=("$label" "$where")
  done <"$MENU_FILE"
  local choice
  choice="$(zenity "${zenity_args[@]}" 2>/dev/null || true)"
  [[ -z "$choice" ]] && return 1
  echo "${LABEL_TO_ID[$choice]:-}"
}

main() {
  if [[ ! -f "$MENU_FILE" ]]; then
    zenity --error --text="Menu file not found:\n$MENU_FILE" 2>/dev/null || true
    exit 1
  fi

  load_menu
  if [[ ${#MENU_LINES[@]} -eq 0 ]]; then
    zenity --error --text="No entries in $MENU_FILE" 2>/dev/null || true
    exit 1
  fi

  if [[ -n "${TURTLEPC_PICK_ID:-}" ]]; then
    run_entry "$TURTLEPC_PICK_ID"
    exit 0
  fi

  local picked_id=""

  if command -v wofi >/dev/null 2>&1; then
    # Wofi available: use it only. Esc / cancel must NOT open zenity.
    picked_id="$(pick_with_wofi || true)"
    [[ -z "$picked_id" ]] && exit 0
    run_entry "$picked_id"
    exit 0
  fi

  # Wofi not installed — zenity fallback only.
  picked_id="$(pick_with_zenity || true)"
  [[ -z "$picked_id" ]] && exit 0
  run_entry "$picked_id"
}

main "$@"
