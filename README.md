# TurtlePC Launcher

Single source of truth for the TurtlePC dock launcher — two searchable icon menus (sites and terminal commands) on Pop!_OS 24.04 COSMIC.

## Folder layout

```
turtlepc-launcher/
├── install.sh                  ← run this to (re)install everything
├── README.md                   ← this file
│
├── scripts/
│   ├── turtlepc-launcher.sh          ← main launcher (takes "sites" or "term")
│   ├── turtlepc-launcher-sites.menu  ← local URLs (edit to add/remove)
│   ├── turtlepc-launcher-term.menu   ← terminal commands (edit to add/remove)
│   ├── turtlepc-launcher.menu        ← legacy combined menu (unused)
│   └── turtlepc-launcher-test.sh     ← test all entries without GUI
│
├── icons/
│   ├── scalable/
│   │   ├── turtlepc-term.svg         ← purple ❯_ icon (Terminal dock)
│   │   ├── turtlepc-sites.svg        ← teal globe icon (Sites dock)
│   │   └── turtlepc-*.svg            ← legacy per-service icons
│   └── turtlepc-term.png             ← 48×48 raster fallback
│
├── desktop/
│   ├── turtlepc-term.desktop         ← "TurtlePC Terminal" dock entry
│   ├── turtlepc-sites.desktop        ← "TurtlePC Sites" dock entry
│   └── turtlepc-*.desktop            ← legacy per-service entries (NoDisplay)
│
└── docs/
    ├── turtlepc-dock-favorites.md    ← dock order and usage
    └── turtlepc-dock-icons.md        ← how to change icons
```

## Clone

```bash
git clone git@github.com:turtlecatcher08/turtlepc-launcher.git
cd turtlepc-launcher
```

## Install / reinstall

```bash
./install.sh
```

This copies icons → `~/.local/share/icons/hicolor/`  
copies desktop files → `~/.local/share/applications/`  
restores COSMIC dock favorites + applet order  
then restarts `cosmic-panel`.

## Dock layout

After install:

```
[Term ❯_] [Sites 🌐]  [Launcher] [Workspaces] [App grid]  Cursor · Terminal · Obsidian · Firefox · Files · Settings
```

## Adding a site

Edit `scripts/turtlepc-launcher-sites.menu`:

```
my-app|My App|Chrome|browser|http://127.0.0.1:9000/
```

## Adding a terminal command

Edit `scripts/turtlepc-launcher-term.menu`:

```
htop|System monitor|Ghostty|ghostty|htop
```

Format: `id|label|where|kind|payload`  
Kinds: `browser`, `ghostty`, `exec`

## Test all entries

```bash
./scripts/turtlepc-launcher-test.sh all
```

## Run directly (bypass menu)

```bash
TURTLEPC_PICK_ID=ollama-list ./scripts/turtlepc-launcher.sh term
```

## Ghostty grid size

Ghostty opens at **122 columns × 25 rows** (set in `~/.config/ghostty/config.ghostty` and passed via `--window-width/height` in the launcher). Override with env:

```bash
TURTLEPC_GHOSTTY_COLS=160 TURTLEPC_GHOSTTY_ROWS=40 ./scripts/turtlepc-launcher.sh term
```

## Troubleshoot

- **Log:** `~/.local/state/turtlepc-launcher.log`
- **Dock order reset by COSMIC Settings:** re-run `./install.sh`
- **Icon not showing:** `gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor && killall cosmic-panel`
