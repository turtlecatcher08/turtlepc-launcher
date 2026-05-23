# TurtlePC dock — order, gap, and icons

## Dock order (left → right)

Pinned order is in:

`~/.config/cosmic/com.system76.CosmicAppList/v1/favorites`

Current layout:

1. **TurtlePC Sites** (grid icon) — local URLs  
2. **TurtlePC Terminal** (Ghostty icon) — commands  
3. **Cursor**, Cosmic Terminal, Obsidian, Firefox, Files, Settings  

Before those pins, COSMIC always shows **Launcher**, **Workspaces**, and **App menu** (not configurable via `favorites`).

After editing `favorites`, restart the dock:

```bash
killall cosmic-panel
```

You can also drag icons on the dock to reorder (COSMIC may rewrite `favorites`).

## Thin line on the right (not between pins)

The **narrow vertical line** before the status/notification icons is a **COSMIC dock section divider** (between the app-list applet and the system tray). It is **not** something you can place between two pinned apps.

Do **not** add a fake “spacer” app pin — it uses a full icon slot and looks like a missing icon with a huge gap.

If you need a visual break after TurtlePC, keep only **Sites** + **Terminal** at the start of `favorites`; the next pin (Cursor) sits directly beside them with normal spacing.

## How to change icons

Icons come from the `Icon=` line in each `.desktop` file:

| Launcher | File | Default icon name |
|----------|------|-------------------|
| Sites | `~/.local/share/applications/turtlepc-sites.desktop` | `web-browser` |
| Terminal | `~/.local/share/applications/turtlepc-term.desktop` | `com.mitchellh.ghostty` |
| Spacer | `~/.local/share/applications/turtlepc-dock-gap.desktop` | `turtlepc-dock-gap` |

### Option A — Pick a name from an icon theme (easiest)

1. Browse icons on disk, for example:
   - **COSMIC:** `/usr/share/icons/Cosmic/scalable/apps/`
   - **Pop:** `/usr/share/icons/Pop/48x48/apps/` or `.../64x64/`
   - **Your custom:** `~/.local/share/icons/hicolor/scalable/apps/`
2. Use the **filename without extension** as `Icon=`, e.g. `Icon=appgrid` or `Icon=utilities-system-monitor`.
3. Run:
   ```bash
   update-desktop-database ~/.local/share/applications
   killall cosmic-panel
   ```

Search by keyword:

```bash
find /usr/share/icons/Cosmic /usr/share/icons/Pop -iname '*browser*' -o -iname '*terminal*' -o -iname '*server*' 2>/dev/null | head -30
```

### Option B — Use your own PNG/SVG

1. Copy the file to:
   `~/.local/share/icons/hicolor/scalable/apps/my-sites-icon.svg`
2. Set in the desktop file:
   `Icon=my-sites-icon`
3. Refresh cache and dock (commands above).

### Option C — GUI icon pickers

- Install and run **Icon Library** / **GNOME Icon Browser** if available:
  `sudo apt install gnome-icon-theme-gnome` (package name may vary)
- Or open **COSMIC Files** and preview SVG/PNG under `/usr/share/icons/Cosmic/scalable/apps/`.

### Suggested icon names (Pop/COSMIC)

| Launcher | Alternatives to try |
|----------|---------------------|
| Sites | `web-browser`, `internet-web-browser`, `appgrid`, `network-server` |
| Terminal | `com.mitchellh.ghostty`, `utilities-terminal`, `org.gnome.Terminal` |

## Wider spacing on the whole dock

**Settings → Desktop → Dock** — adjust padding/spacing if your COSMIC build exposes it.

Config files (advanced): `~/.config/cosmic/com.system76.CosmicPanel.Dock/v1/spacing` and `padding`.
