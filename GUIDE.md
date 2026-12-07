---
title: niri + Noctalia Beginner Guide
description: Practical guide for using this Fedora niri + Noctalia dotfiles setup.
audience: beginner-to-advanced
---

# niri + Noctalia Guide

This repo sets up a cohesive desktop:

- **niri** = Wayland compositor (windows, workspaces, keybinds)
- **Noctalia** = shell UI (bar, launcher, notifications, control center, clipboard, lock, wallpaper, OSD, session menu)
- **Luciole** = file manager (Noctalia ecosystem)
- **Ghostty** = terminal (config managed elsewhere)

> `Mod` means the **Super/Windows** key.

## 1. Quick start

1. Install packages and stow the repo (see [`README.md`](./README.md)).
2. Log into the **Niri** session from the greeter.
3. Press `Mod+Shift+/` to open the hotkey overlay.

If you need a text console (TTY): `Ctrl+Alt+F3` (log in, run commands), then `Ctrl+Alt+F1`/`F2` to return to GUI (depends on system).

## 2. Essential keybinds (this setup)

### Apps / shell

| Keys | Action |
|---|---|
| `Mod+T` | Open terminal (Ghostty) |
| `Mod+E` | Open file manager (Luciole) |
| `Mod+Space` or `Mod+D` | Launcher |
| `Mod+S` | Control Center |
| `Mod+Alt+V` | Clipboard history |
| `Mod+Alt+Escape` | Session menu |
| `Mod+Shift+,` | Noctalia settings |
| `Super+L` (or `Super+Alt+L`) | Lock screen |
| `Alt+F4` | Close window |
| `Mod+Shift+/` | Show keybind help overlay |

### Media / hardware keys

| Keys | Action |
|---|---|
| Volume keys | Volume up/down/mute (Noctalia OSD) |
| Mic mute key | Mic mute |
| Brightness keys | Brightness up/down |
| Media keys | Play/pause/next/previous (Noctalia/playerctl) |

### Screenshots (niri built-in)

| Keys | Action |
|---|---|
| `Print` | Screenshot (interactive) |
| `Ctrl+Print` | Screenshot screen |
| `Alt+Print` | Screenshot window |

Screenshots save to `~/Pictures/Screenshots/` by default.

## 3. Daily workflow

### Launcher / apps
- Press `Mod+Space`, type an app name, press Enter.

### Wi-Fi / Bluetooth / audio / notifications
- Press `Mod+S` for Control Center.
- Use Noctalia panels/settings for Wi-Fi, Bluetooth, audio, notifications.

### Clipboard
- Press `Mod+Alt+V` for clipboard history.
- CLI: `noctalia msg clipboard-text`, `noctalia msg clipboard-clear`.

### Wallpaper / appearance
- Change wallpaper/appearance in Noctalia Settings.
- If using the greeter, sync look to greeter:

```bash
noctalia msg greeter-sync
```

### Lock / session
- Lock: `Super+Alt+L`
- Session menu: `Mod+Alt+Escape`

## 4. Window management (niri basics)

niri is a **scrollable tiling** compositor (windows are arranged in columns).

### Focus / move

| Keys | Action |
|---|---|
| `Mod+H/J/K/L` (or arrows) | Focus column/window |
| `Mod+Ctrl+H/J/K/L` (or arrows) | Move column/window |
| `Mod+Home` / `Mod+End` | Focus first/last column |
| `Mod+Ctrl+Home` / `Mod+Ctrl+End` | Move column to first/last |

### Workspaces

| Keys | Action |
|---|---|
| `Mod+U` / `Mod+I` | Focus workspace down/up |
| `Mod+Page_Down` / `Mod+Page_Up` | Focus workspace down/up |
| `Mod+1..9` | Focus workspace by number |
| `Mod+Ctrl+U/I` | Move column to workspace down/up |
| `Mod+Shift+U/I` | Move workspace down/up |

### Layout / windows

| Keys | Action |
|---|---|
| `Mod+R` | Switch preset column width |
| `Mod+F` | Maximize column |
| `Mod+Shift+F` | Fullscreen window |
| `Mod+V` | Toggle floating/tiling |
| `Mod+Shift+V` | Switch focus floating/tiling |
| `Mod+C` | Center column |
| `Mod+W` | Toggle tabbed column display |
| `Mod+Q` | Close window |
| `Mod+O` | Toggle overview |

### Mouse/touchpad (laptop-friendly defaults)
- Touchpad: `tap`, `natural-scroll`, and `dwt` (disable-while-typing) are enabled.
- Tune per laptop in `~/.config/niri/config.kdl` under `input.touchpad` (accel, scroll method, click method, etc.).

## 5. Config files (what to edit)

### Repo-managed (stowed)
- `~/.config/niri/config.kdl` — niri config (keybinds, input, outputs, startup, cursor)
- `~/.config/noctalia/config.toml` — minimal Noctalia baseline
- `~/.config/luciole/config.toml` — Luciole baseline
- `~/.icons/Posy_Cursor/` — cursor theme (Posy's Cursor)

### Not stowed (system)
- `system/noctalia-greeter/greeter.toml` -> deploy to `/var/lib/noctalia-greeter/greeter.toml`
- `system/greetd/config.toml` is a reference for `/etc/greetd/config.toml`

### GUI/runtime state (not in repo)
- `~/.local/state/noctalia/settings.toml` — Noctalia GUI overrides (wins over repo config)
- `~/.config/luciole/settings.toml` — Luciole GUI overrides

## 6. Common customizations

### Monitor layout (per machine)
```bash
niri msg outputs
```
Then edit the `output` block in `~/.config/niri/config.kdl`.

### Keyboard layout
Edit `input.keyboard.xkb` in `~/.config/niri/config.kdl` (layout/variant/options).

### Cursor size (HiDPI)
Default is `32`. If the cursor looks small, set both values in `~/.config/niri/config.kdl`:

- `cursor { xcursor-size 48; }` (or `64`)
- `environment { XCURSOR_SIZE "48"; }`

Then reload: `niri msg action load-config-file`.

### Change keybinds
Edit `binds { ... }` in `~/.config/niri/config.kdl`. Validate after changes:

```bash
niri validate
```

Reload niri config without restarting session:

```bash
niri msg action load-config-file
```

## 7. Troubleshooting

### Config errors
```bash
niri validate
```

### niri logs
```bash
journalctl --user-unit=niri -b --no-pager | tail -n 200
```

### Noctalia command check
```bash
noctalia msg --help
noctalia msg panel-toggle launcher
```

### "My Noctalia config change didn't apply"
Noctalia GUI state may override repo config:
- check `~/.local/state/noctalia/settings.toml`

### Black screen in VM
niri needs working GPU acceleration. For QEMU/libvirt virtio-gpu, enable 3D acceleration (virgl) + SPICE GL.

### Greeter issues
```bash
sudo systemctl status greetd --no-pager
journalctl -u greetd -b --no-pager | tail -n 120
```

## 8. Low-resource mode

This setup defaults to low resource use:
- niri animations: disabled (`animations { off; }` in `~/.config/niri/config.kdl`)
- Noctalia backdrop: disabled (`[backdrop].enabled = false` in `~/.config/noctalia/config.toml`)

To re-enable visuals, toggle those settings and reload:

```bash
niri msg action load-config-file
```

## 9. Advanced tips

- Keep machine-specific values (outputs/xkb) local; keep repo host-agnostic.
- Prefer Noctalia IPC (`noctalia msg ...`) for shell actions in keybinds.
- Use `niri msg action --help` to discover available niri actions.
- After changing dotfiles: `git pull && stow -R .`
