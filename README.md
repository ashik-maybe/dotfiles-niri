# dotfiles-niri

Fedora dotfiles for a cohesive **niri + Noctalia** desktop (stow-managed).

## What's stowed (`stow .` -> `$HOME`)

- `.config/niri/config.kdl`
- `.config/noctalia/config.toml`
- `.config/luciole/config.toml`
- `.fonts/Inter/` (UI), `.fonts/IntoneMonoNerdFont/` (terminal)
- `.icons/Posy_Cursor/` (cursor theme)

`system/`, `README.md`, `.git*` are ignored by `.stow-local-ignore`.

## Install (Fedora)

```bash
# Core
sudo dnf install -y niri noctalia xwayland-satellite xdg-desktop-portal-gtk xdg-desktop-portal-gnome stow git

# Terra (Ghostty / Luciole / Noctalia greeter)
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

sudo dnf install -y ghostty luciole-nightly
sudo dnf install -y greetd noctalia-greeter

# Optional: polkit agent, keyring, brightness/media helpers
sudo dnf install -y lxqt-policykit gnome-keyring brightnessctl playerctl
```

> niri (>= 25.08) auto-integrates `xwayland-satellite`; don't spawn it manually or set `DISPLAY`.

## Setup

```bash
cd ~ && git clone <YOUR_REPO_URL> dotfiles-niri && cd dotfiles-niri
mkdir -p ~/.config/niri ~/.config/noctalia ~/.config/luciole ~/Pictures/Screenshots
stow -n -v .   # preview
stow .         # apply
fc-cache -f ~/.fonts
```

Fonts: UI = `Inter` (variable), Terminal = `IntoneMono Nerd Font` (set in your Ghostty config; managed elsewhere).

## Verify

```bash
niri validate
journalctl --user-unit=niri -b --no-pager | tail -n 200
noctalia msg --help
```

## Noctalia greeter (system config, not stowed)

Deploy config (template: `system/noctalia-greeter/greeter.toml`, target: `/var/lib/noctalia-greeter/greeter.toml`):

```bash
./system/setup-greeter.sh
# or manually:
sudo noctalia-greeter-apply-appearance --setup-system
GREETER_USER="$(sudo noctalia-greeter-apply-appearance --print-greeter-user)"
sudo install -m 0644 -o "$GREETER_USER" -g "$(id -gn "$GREETER_USER")" \
  system/noctalia-greeter/greeter.toml /var/lib/noctalia-greeter/greeter.toml
```

Point greetd to Noctalia (`/etc/greetd/config.toml`, see `system/greetd/config.toml`):

```toml
[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greetd" # use the actual greeter user
```

Make it the default display manager (from a TTY):

```bash
sudo systemctl disable gdm      # or sddm/lightdm if used
sudo systemctl enable greetd
sudo systemctl reboot            # or: sudo systemctl restart greetd
```

After theming in Noctalia, sync greeter appearance: `noctalia msg greeter-sync`.

## Notes

- **Host-agnostic:** set per-machine `output`/`xkb` in `~/.config/niri/config.kdl` (`niri msg outputs`).
- **Laptop defaults:** touchpad `tap`, `natural-scroll`, and `dwt` enabled (tune in `config.kdl`).
- **Cursor:** Posy's Cursor is set (size `32`). If it looks small on HiDPI, change both `cursor.xcursor-size` and `XCURSOR_SIZE` in `~/.config/niri/config.kdl` to `48` (or `64`), then run `niri msg action load-config-file`.
- **Noctalia state:** GUI overrides live in `~/.local/state/noctalia/settings.toml` (not tracked).
- **Greeter font:** `~/.fonts` may not be visible to greeter; install Inter system-wide or sync after selecting a system font.
- **VMs:** virtio-gpu needs 3D accel (virgl) + SPICE GL, or niri may show a black screen.
- **Update:** `git pull && stow -R .`

## Layout

```text
.config/{niri,noctalia,luciole}/   .fonts/{Inter,IntoneMonoNerdFont}/   .icons/Posy_Cursor/
system/{noctalia-greeter/greetd config,setup-greeter.sh}
```
