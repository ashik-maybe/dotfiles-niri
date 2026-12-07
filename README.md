# Niri + Noctalia Dotfiles (Fedora)

A clean, host-agnostic dotfiles setup for a cohesive **niri** (Wayland compositor) + **Noctalia** (desktop shell) workflow on Fedora.

> **New to this setup?** Start here for install, then read [`GUIDE.md`](./GUIDE.md) for keybinds, daily usage, and troubleshooting.

## First 30 seconds

- `Super + Space` — open app launcher
- `Super + E` — open files
- `Alt + F4` — close window
- `Super + L` — lock screen
- `Super + Shift + /` — show keybind help

## What this includes

- **niri** config (tiling workflow, keybinds, laptop-friendly input defaults)
- **Noctalia** baseline config (shell UI: bar/launcher/notifications/control center/lock/wallpaper/OSD)
- **Luciole** baseline config (file manager)
- **Fonts:** Inter (UI) + IntoneMono Nerd Font (terminal)
- **Cursor:** Posy's Cursor (vendored)
- **Greeter:** Noctalia greeter templates/scripts (system deploy, not stowed)

## Repository layout

```text
.
├── .config/
│   ├── niri/config.kdl
│   ├── noctalia/config.toml
│   └── luciole/config.toml
├── .fonts/
│   ├── Inter/
│   └── IntoneMonoNerdFont/
├── .icons/
│   └── Posy_Cursor/
├── system/
│   ├── greetd/config.toml
│   ├── noctalia-greeter/greeter.toml
│   └── setup-greeter.sh
├── GUIDE.md
└── README.md
```

## 1. Install packages (Fedora)

### Core

```bash
sudo dnf install -y niri noctalia xwayland-satellite xdg-desktop-portal-gtk xdg-desktop-portal-gnome stow git
```

### Terra repo (for Ghostty / Luciole / Noctalia greeter)

```bash
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
```

### Apps + greeter

```bash
sudo dnf install -y ghostty luciole-nightly greetd noctalia-greeter
```

### Optional (recommended)

```bash
sudo dnf install -y lxqt-policykit gnome-keyring brightnessctl playerctl
```

> niri (>= 25.08) auto-integrates `xwayland-satellite`. Do not spawn it manually and do not set `DISPLAY`.

## 2. Stow the dotfiles

```bash
cd ~
git clone <YOUR_REPO_URL> dotfiles-niri
cd dotfiles-niri

mkdir -p ~/.config/niri ~/.config/noctalia ~/.config/luciole ~/Pictures/Screenshots
stow -n -v .   # preview
stow .         # apply
```

What gets linked into `$HOME`:

- `.config/niri/config.kdl`
- `.config/noctalia/config.toml`
- `.config/luciole/config.toml`
- `.fonts/Inter/`
- `.fonts/IntoneMonoNerdFont/`
- `.icons/Posy_Cursor/`

## 3. Fonts

Fonts are vendored in this repo and stowed to `~/.fonts/`.

```bash
fc-cache -f ~/.fonts
fc-list | rg "Inter|IntoneMono"
```

- **UI font (Noctalia):** `Inter`
- **Terminal font (Ghostty):** `IntoneMono Nerd Font` (set in Ghostty config)

## 4. Verify the niri session

```bash
niri validate
journalctl --user-unit=niri -b --no-pager | tail -n 200
```

Helpful checks:

```bash
niri msg outputs
noctalia msg --help
```

## 5. Noctalia greeter (optional, system config)

The greeter config is stored in this repo as a template and must be deployed to the system path:

- Template: `system/noctalia-greeter/greeter.toml`
- Target: `/var/lib/noctalia-greeter/greeter.toml`

Deploy with the helper script:

```bash
./system/setup-greeter.sh
```

Then configure greetd (`/etc/greetd/config.toml`; reference: `system/greetd/config.toml`):

```toml
[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greetd" # use the actual greeter user
```

### Make it the default display manager

Run this from a TTY (text console): press `Ctrl+Alt+F3`, log in, then run:

```bash
sudo systemctl disable gdm      # or sddm/lightdm if used
sudo systemctl enable greetd
sudo systemctl reboot
```

After logging in and theming Noctalia, sync greeter appearance:

```bash
noctalia msg greeter-sync
```

## Notes

- **Host-agnostic by design:** monitor (`output`) and keyboard (`xkb`) settings are intentionally left per-machine. Use `niri msg outputs` to configure displays.
- **Beginner-friendly defaults:** app window buttons (CSD) are enabled, with familiar shortcuts (`Alt+F4`, `Super+L`, `Super+E`).
- **Laptop defaults:** touchpad tap, natural scroll, and disable-while-typing (`dwt`) are enabled.
- **Cursor:** Posy's Cursor is configured (size `32`). For HiDPI, change both `cursor.xcursor-size` and `XCURSOR_SIZE` in `~/.config/niri/config.kdl` (e.g. `48`), then run `niri msg action load-config-file`.
- **Low-resource mode:** niri animations are disabled and Noctalia backdrop is disabled by default. Re-enable in `~/.config/niri/config.kdl` (`animations`) and `~/.config/noctalia/config.toml` (`[backdrop].enabled`).
- **Noctalia GUI state:** runtime GUI overrides live in `~/.local/state/noctalia/settings.toml` (not tracked).
- **Greeter font note:** `~/.fonts` may not be visible to the greeter user. Install Inter system-wide or sync after selecting a system font.
- **VMs:** virtio-gpu needs 3D acceleration (virgl) + SPICE GL, or niri may show a black screen.
- **Updating:** `git pull && stow -R .`

## Next steps

- Read [`GUIDE.md`](./GUIDE.md) for keybinds, daily workflows, and troubleshooting.
- Customize per-machine values in `~/.config/niri/config.kdl` (outputs/xkb).
