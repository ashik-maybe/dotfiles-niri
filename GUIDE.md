# Guide

## Stack

- **Umbriel** — Wayland compositor (stacking layout, decorations, blur/shadow).
- **Noctalia** — shell (bar, launcher, dock, control center, notifications, window switcher).
- **Luciole** — file manager.

UX is GNOME-inspired (stacking + decorated windows, familiar shortcuts) while keeping the Noctalia palette/look.

## Config layering

### Umbriel

- Base (tracked): `~/.config/umbriel/config.toml`
- Optional includes (from the base): `noctalia.toml` and `machines/local.toml` (both optional).
- Per-machine outputs: copy `.config/umbriel/machines/local.toml.example` to `~/.config/umbriel/machines/local.toml` (gitignored) and define outputs there. Keep resolutions/positions/scales out of the tracked base config.

Example `machines/local.toml`:

```toml
[output."DP-1"]
mode = "highest_resolution"
scale = 1.0
position = [0, 0]

[output."HDMI-A-1"]
enabled = false
```

### Noctalia

- Base (tracked): `~/.config/noctalia/config.toml`
- GUI-managed state (wins over base): `~/.local/state/noctalia/settings.toml`

If a setting seems ignored, check the GUI state file — it takes precedence.

### Luciole

- Preferences: `~/.config/luciole/config.toml`
- Colors are supplied by Noctalia's generated `colors.toml` template (not hand-edited here).

## Keybind quick reference

| Key | Action |
| --- | --- |
| `Super` | Launcher (Noctalia) |
| `Mod+O` | Overview toggle |
| Top-left hot corner | Open overview (500 ms delay) |
| `Alt+Tab` / `Alt+Shift+Tab` | Window switcher (hold / reverse) |
| `Mod+Return` | Terminal (Alacritty) |
| `Mod+E` | File manager (Luciole) |
| `Mod+B` | Browser (Firefox) |
| `Mod+Q` | Close window |
| `Mod+F` | Toggle fullscreen |
| `Mod+M` | Toggle maximize-to-edges |
| `Mod+Shift+D` | Toggle dock |
| `Mod+Left/Right/Up/Down` | Focus window by direction |
| `Mod+1`–`Mod+5` | Switch workspace 1–5 |
| `Mod+Escape` | Quit session |
| Media / brightness keys | Routed to Noctalia (volume/media/brightness) |

`Mod` is `Super` (see `mod_key` in the Umbriel config).

## Layout and windows

- **Stacking** layout with decorated windows (title bar on, minimize/maximize/close buttons).
- **Drop zones** enabled: dragging to edges/corners snaps/maximizes/regions (top = maximize, corners/edges = region).
- Extent presets: 1/3, 1/2, 2/3.
- Window rules: blur enabled globally; Noctalia app floats at a default size; picture-in-picture floats bottom-right; GNOME Text Editor uses no border/shadow/title bar.
- Layer rules: blur for Noctalia bar/notification/dock/panel/attached-panel/osd/desktop-widget layers (with tuned alpha/optimization).

## Bar, launcher, dock (Noctalia)

- Top bar, solid, capsule off, Inter font, clock centered, launcher left, system widgets + control center + session right.
- Launcher: floating, centered, full layout with app grid.
- Dock: left, auto-hide, 48px icons, pinned `firefox`, `luciole`, `alacritty`.
- Responsive per-monitor overrides (examples in config): `Virtual-1` (smaller bar/margins/font, dock bottom 36px, trimmed bar end widgets) and `eDP-1` (laptop-tuned bar).

## Templates / theming

- Theme mode `dark`, `sync_color_scheme = true`.
- Built-in templates enabled: `alacritty`, `btop`, `umbriel`, `luciole`.
- Community templates enabled: `pywalfox`, `fastfetch`, `starship`.
- Wallpaper directory: `/usr/share/backgrounds`. Backdrop disabled.
- Palette is Noctalia's built-in default (no palette file shipped).

## Troubleshooting

- **VM / no 3D acceleration**: expect poor performance or compositor issues; ensure 3D acceleration is enabled in the VM. The `Virtual-1` monitor overrides keep the bar/dock conservative for small VM displays.
- **Config errors**: run `umbriel config validate`, `noctalia config validate`, and `luciole config validate ~/.config/luciole/config.toml`. Fix the reported file/line before restarting.
- **GUI overrides winning**: Noctalia GUI state lives in `~/.local/state/noctalia/settings.toml` and overrides `~/.config/noctalia/config.toml`. Edit or remove the conflicting key in the state file if a base-config change appears ignored.
- **Cursor/icons not applied**: re-run `fc-cache -f ~/.fonts` and confirm `~/.icons/Posy_Cursor/` exists; Umbriel also exports `XCURSOR_THEME`/`XCURSOR_SIZE`.
- **Cursor case**: the theme directory must be named exactly `Posy_Cursor` (case-sensitive). A `Posy's-improved-cursors` folder will not match the `Posy_Cursor` setting.
- **Recent-files warning**: a `gvfsd-recent` "recently-used.xbel" missing-file warning is expected while Luciole's `remember_recent = false` is set; it is harmless.
- **Per-machine display issues**: put output mode/scale/position in `~/.config/umbriel/machines/local.toml` (not the tracked base config).

## Cohesion tokens, hot corners and resize mode

- **Tokens**: corner radius `12` (surfaces) / `8` (inset) / `0` (bar); spacing base `8` (`gap = 8`, bar padding/spacing aligned). Motion: `250ms` / `easeout` default with spring curves for windows/workspaces/overview/border (`spring:1,900` / `1,800` / `1,1000`); window drag physics off. Elevation is flat (no shadow); palette is Noctalia's built-in default.
- **Hot corners**: top-left → overview (`overview-open`, 400 ms). Top-right → control center (`noctalia msg panel-toggle control-center`, 400 ms). Bottom corners disabled. Note: corners are inactive over fullscreen (`bubble`).
- **Resize submap**: `Mod+R` enters resize mode. `H/J/K/L` or arrows resize by `±0.02` (fine); `Shift+H/J/K/L` by `±0.1` (coarse). `Escape` or `Return` exits (resets submap).
- **Resources / reduced motion**: blur is enabled only on the dock layer (`^noctalia-dock$`); other Noctalia layers have blur off. Window switcher uses compact style. Wallpaper and lockscreen use fade transitions. For reduced motion, set `[animation].enabled = false` (Umbriel) and `[shell.animation].enabled = false` (Noctalia).
- **Validation**: `umbriel config validate` · `noctalia config validate`

## QoL bindings

- `Mod+Ctrl+Equal/Minus` volume, `XF86AudioMicMute` mic mute.
- `Mod+Page_Up/Down`, `Mod+U/I`, `Mod+Ctrl+Page_Up/Down`, `Mod+Ctrl+U/I`, `Mod+WheelUp/Down` (150 ms cooldown) switch/move workspaces.
- `Mod+Home/End` first/last workspace; `Mod+Shift+Home/End` and `Mod+Shift+1..5` move the window.
- `Mod+Shift+V` clipboard panel, `Mod+V` notifications panel, `Mod+Shift+Slash` keybind cheatsheet, `Mod+Shift+Tab` reverse switcher.
- `Mod+MouseMiddle` maximize-to-edges, `Mod+MouseBack/Forward` previous/next window, `Mod+TouchpadScrollUp/Down` volume.
- `Mod+Shift+Return` terminal fallback, `Mod+Colon` launcher.
