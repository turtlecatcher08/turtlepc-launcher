#!/usr/bin/env bash
# TurtlePC launcher — install / reinstall all files from this repo folder.
# Run after a fresh clone or after editing any file here.
# Safe to re-run (idempotent).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing TurtlePC launcher from $REPO"

# ── 1. Icons ────────────────────────────────────────────────────────────────
HICOLOR="$HOME/.local/share/icons/hicolor"
mkdir -p "$HICOLOR/scalable/apps" "$HICOLOR/48x48/apps"

for svg in "$REPO/icons/scalable/"*.svg; do
  cp "$svg" "$HICOLOR/scalable/apps/"
  echo "  icon: $(basename "$svg")"
done

if [[ -f "$REPO/icons/turtlepc-term.png" ]]; then
  cp "$REPO/icons/turtlepc-term.png" "$HICOLOR/48x48/apps/"
  echo "  icon: turtlepc-term.png"
fi

gtk-update-icon-cache -f -t "$HICOLOR" 2>/dev/null || true

# ── 2. Desktop entries (substitute __REPO_ROOT__ → clone path) ───────────────
APPS="$HOME/.local/share/applications"
mkdir -p "$APPS"
chmod +x "$REPO/scripts/turtlepc-launcher.sh" "$REPO/scripts/turtlepc-launcher-test.sh"

for desktop in "$REPO/desktop/"*.desktop; do
  name="$(basename "$desktop")"
  sed "s|__REPO_ROOT__|$REPO|g" "$desktop" > "$APPS/$name"
  echo "  desktop: $name"
done

update-desktop-database "$APPS"

# ── 4. Restore dock favorites order (Terminal first, then Sites) ─────────────
FAVORITES="$HOME/.config/cosmic/com.system76.CosmicAppList/v1/favorites"
mkdir -p "$(dirname "$FAVORITES")"
cat > "$FAVORITES" <<'EOF'
[
    "turtlepc-term",
    "turtlepc-sites",
    "cursor",
    "com.system76.CosmicTerm",
    "obsidian",
    "firefox",
    "com.system76.CosmicFiles",
    "com.system76.CosmicSettings"
]
EOF
echo "  favorites: updated"

# ── 5. Restore dock applet order (AppList first → buttons after) ─────────────
DOCK_CENTER="$HOME/.config/cosmic/com.system76.CosmicPanel.Dock/v1/plugins_center"
if [[ -f "$DOCK_CENTER" ]]; then
  cat > "$DOCK_CENTER" <<'EOF'
Some([
    "com.system76.CosmicAppList",
    "com.system76.CosmicPanelLauncherButton",
    "com.system76.CosmicPanelWorkspacesButton",
    "com.system76.CosmicPanelAppButton",
    "com.system76.CosmicAppletMinimize",
])
EOF
  echo "  dock plugins_center: updated"
fi

# ── 6. Restart dock ───────────────────────────────────────────────────────────
killall cosmic-panel 2>/dev/null || true
echo ""
echo "Done. Dock restarted."
echo "If icons don't appear, log out and back in."
