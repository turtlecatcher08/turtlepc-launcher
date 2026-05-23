# TurtlePC dock — two launchers

Two dock icons replace the old single **TurtlePC** menu.

| Dock icon | Opens | Menu file |
|-----------|--------|-----------|
| **TurtlePC Sites** | Local URLs in Chrome app windows | `scripts/turtlepc-launcher-sites.menu` |
| **TurtlePC Terminal** | Commands in Ghostty (122×25) | `scripts/turtlepc-launcher-term.menu` |

Both use **wofi** with a search bar. **Esc** closes the picker only (no second zenity dialog).

## Dock order

After the built-in launcher/workspaces/app-menu: **Sites** → **Terminal** → Cursor, Cosmic Terminal, Obsidian, Firefox, Files, Settings.

- Order file: `~/.config/cosmic/com.system76.CosmicAppList/v1/favorites`
- **Change icons:** [turtlepc-dock-icons.md](turtlepc-dock-icons.md)
- Thin line before status icons is native COSMIC (not addable between favorites)

## Use

1. Click **TurtlePC Sites** or **TurtlePC Terminal** on the dock.
2. Type to filter, **Enter** to run, **Esc** to cancel.

## Customize

Edit the matching menu file (format: `id|label|where|kind|payload`).

| kind | Runs in |
|------|---------|
| `browser` | Chrome `--app=URL` |
| `ghostty` | Ghostty with command + interactive shell |
| `exec` | Shell command (e.g. OpenClaw dashboard) |

After edits, click the dock icon again.

## Files

| Path | Purpose |
|------|---------|
| `scripts/turtlepc-launcher.sh` | Shared launcher (`sites` or `term`) |
| `~/.local/share/applications/turtlepc-sites.desktop` | Sites dock entry |
| `~/.local/share/applications/turtlepc-term.desktop` | Terminal dock entry |
| `~/.config/wofi/style.css` | Picker theme |
| `~/.local/state/turtlepc-launcher.log` | Debug log |

## Environment

| Variable | Default |
|----------|---------|
| `TURTLEPC_GHOSTTY_COLS` / `ROWS` | `122` / `25` |
| `TURTLEPC_TERMINAL` | `/usr/bin/ghostty` |
| `TURTLEPC_BROWSER` | `/usr/bin/google-chrome-stable` |

## Troubleshooting

- **Esc opens old list dialog** — fixed: zenity only runs if wofi is not installed. Remove stray **TurtlePC (legacy)** from dock favorites.
- **Ghostty flashes and closes** — was a script trim bug (fixed). Log: `~/.local/state/turtlepc-launcher.log`
- **Test entries:** `./scripts/turtlepc-launcher-test.sh all`

## Hub bookmarks

`port-dashboard/local_sites.json` still feeds `http://127.0.0.1:17390/hub`. The **TurtlePC Sites** menu is the dock shortcut list; keep both in sync if you add URLs.
