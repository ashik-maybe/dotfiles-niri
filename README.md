# dotfiles-niri

Fedora dotfiles for a cohesive **niri + Noctalia** desktop.

This repo is designed to be stowed into your home directory:

- stow-managed (to `$HOME`): `.config/niri`, `.config/noctalia`, `.config/luciole`, `.config/ghostty`, `.fonts`
- reference-only (system path, not stowed): `system/noctalia-greeter/greeter.toml`

Noctalia provides the shell UX (bar, launcher, notifications, lock screen, wallpaper/backdrop, OSD, session menu). niri is the compositor.

## What gets linked by `stow .`

- `~/.config/niri/config.kdl`
- `~/.config/noctalia/config.toml`
- `~/.config/luciole/config.toml`
- `~/.config/ghostty/config`
- `~/.fonts/Inter/*` (UI font)
- `~/.fonts/IntoneMonoNerdFont/*` (terminal font)

`README.md`, `.git*`, and `system/` are intentionally ignored by `.stow-local-ignore`.

## 1) Install packages (Fedora)

### Core desktop

```bash
sudo dnf install -y \
  niri \
  noctalia \
  xwayland-satellite \
  xdg-desktop-portal-gtk \
  xdg-desktop-portal-gnome \
  stow \
  git
```

> `xwayland-satellite` is required for X11 apps. niri (>= 25.08) auto-integrates it; do not spawn it manually.

### Terra repo (for Ghostty / Noctalia Greeter)

```bash
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
```

### Ghostty terminal

```bash
sudo dnf install -y ghostty
```

### Luciole file manager (Noctalia ecosystem)

```bash
sudo dnf install -y luciole-nightly
```

### Noctalia Greeter (greetd login screen)

```bash
sudo dnf install -y greetd noctalia-greeter
```

After installing, ensure greetd is configured to run `noctalia-greeter-session`.

### Optional / recommended

```bash
# polkit agent (if you don't use Noctalia's built-in agent / need auth prompts)
sudo dnf install -y lxqt-policykit

# keyring (Secret portal / app credentials)
sudo dnf install -y gnome-keyring

# brightness/audio helpers (usually already present depending on spin)
sudo dnf install -y brightnessctl playerctl
```

## 2) Clone and stow

```bash
cd ~
git clone <YOUR_REPO_URL> dotfiles-niri
cd ~/dotfiles-niri

mkdir -p ~/.config/niri ~/.config/noctalia ~/.config/luciole ~/.config/ghostty ~/Pictures/Screenshots

# preview links
stow -n -v .

# apply
stow .
```

## 3) Refresh fonts

Fonts are vendored in `.fonts/` and stowed to `~/.fonts/`.

```bash
fc-cache -f ~/.fonts
fc-list | rg "Inter|IntoneMono"
```

Expected family names:

- UI (Noctalia): `Inter` (variable)
- Terminal (Ghostty): `IntoneMono Nerd Font`

Ghostty config is stow-managed (`~/.config/ghostty/config`) and sets the terminal font.

## 4) Start / verify niri + Noctalia

- Log into the **niri** session from your display manager (or run `niri-session` from a TTY).
- Verify config:

```bash
niri validate
```

- Check session logs:

```bash
journalctl --user-unit=niri -b --no-pager | tail -n 200
```

Look for `listening on X11 socket` (xwayland-satellite integration) and normal Noctalia startup.

Useful Noctalia commands:

```bash
noctalia msg --help
noctalia msg panel-toggle launcher
```

## 5) Greeter config (system path, manual deploy)

The greeter config is tracked as `system/noctalia-greeter/greeter.toml` but **cannot** be stowed into `$HOME` because the greeter reads:

- `/var/lib/noctalia-greeter/greeter.toml`

Deploy it manually (or run `./system/setup-greeter.sh`):

```bash
sudo noctalia-greeter-apply-appearance --setup-system

GREETER_USER="$(sudo noctalia-greeter-apply-appearance --print-greeter-user)"
sudo install -m 0644 \
  -o "$GREETER_USER" -g "$(id -gn "$GREETER_USER")" \
  system/noctalia-greeter/greeter.toml \
  /var/lib/noctalia-greeter/greeter.toml
```

Then make sure `/etc/greetd/config.toml` points to the Noctalia greeter session wrapper (reference: `system/greetd/config.toml`):

```toml
[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greeter" # or the actual greeter user on your system
```

Use the real `noctalia-greeter-session` path (`command -v noctalia-greeter-session`) and the real greeter user. Restart greetd from a TTY after changes:

```bash
sudo systemctl restart greetd
```

### Optional: sync Noctalia appearance to greeter

After logging into Noctalia, run:

```bash
noctalia msg greeter-sync
```

(or use Settings -> Security -> Noctalia Greeter -> Sync Now). Sync writes to `sync.toml`; `greeter.toml` remains the admin baseline.

## First boot checklist

- [ ] Run `niri validate` (config parses).
- [ ] Set monitor layout in `~/.config/niri/config.kdl` (`niri msg outputs`).
- [ ] Set keyboard layout (`input.keyboard.xkb`) if not US.
- [ ] Confirm audio (PipeWire/WirePlumber), brightness, and network work.
- [ ] Confirm polkit/auth prompts work (install a polkit agent if needed).
- [ ] Open Noctalia settings (`Mod+Shift+Comma`) and tune as desired.
- [ ] If using greeter, deploy template and run Greeter Sync after theming.

## Notes / customization

- **Host-agnostic by default:** configs avoid machine-specific output/keyboard values. Set per-machine `output`/`xkb` in `~/.config/niri/config.kdl` (`niri msg outputs`).
- **Noctalia state:** GUI overrides are stored in `~/.local/state/noctalia/settings.toml` (not tracked). If a repo setting seems ignored, check that file.
- **Greeter font cohesion:** `~/.fonts` may not be visible to the greeter user. For login-screen font cohesion, install the UI font system-wide (e.g. `/usr/local/share/fonts`) or use Sync after selecting a system font.
- **No manual xwayland-satellite spawn:** niri handles it automatically.
- **VMs:** niri needs working GPU acceleration. For QEMU/libvirt virtio-gpu, enable 3D acceleration (virgl) + SPICE GL; without it niri may start with no usable output (black screen).
- **Update:** `git pull && stow -R .` (restow after repo changes).

## Repo layout

```text
dotfiles-niri/
  .config/niri/config.kdl
  .config/noctalia/config.toml
  .config/luciole/config.toml
  .config/ghostty/config
  .fonts/Inter/
  .fonts/IntoneMonoNerdFont/
  system/noctalia-greeter/greeter.toml
  system/greetd/config.toml
  system/setup-greeter.sh
  .stow-local-ignore
  .gitignore
  README.md
```
