# dotfiles-niri

Ultramarine-based Noctalia desktop stack for Fedora: **Umbriel** (compositor) + **Noctalia** (shell) + **Luciole** (file manager). GNOME-inspired UX (stacking, decorated windows, familiar keybind shape) with the Noctalia palette. This repo is managed with GNU Stow.

## What's included

- `.config/umbriel/config.toml` — Umbriel compositor config (stacking layout, title bars, blur/shadow, Posy cursor, keybinds, window/layer rules).
- `.config/umbriel/machines/local.toml.example` — per-machine output template (copy to `local.toml`, gitignored).
- `.config/noctalia/config.toml` — Noctalia shell config (bar, launcher, dock, window switcher, templates/theming). GUI-managed overrides live in `~/.local/state/noctalia/settings.toml` and win over this file.
- `.config/luciole/config.toml` — Luciole preferences (colors come from Noctalia's generated template).
- `.fonts/Inter/` — Inter font files (vendored).
- `.fonts/NerdFontsSymbolsOnly/` — Nerd Font symbols-only TTFs (vendored; no fontconfig alias is configured).
- `.icons/Posy_Cursor/` — Posy cursor theme (vendored; directory name is case-sensitive: `Posy_Cursor`).

## Install

1. Install packages:

   ```sh
   sudo dnf install -y umbriel luciole xdg-desktop-portal-umbriel
   ```

   (Install Noctalia per its upstream instructions for your system.)

2. Clone and stow:

   ```sh
   git clone git@github.com:ashik-maybe/dotfiles-niri.git ~/dotfiles-niri
   cd ~/dotfiles-niri
   stow -n -v .
   stow .
   ```

3. Fonts and cursor:

   ```sh
   fc-cache -f ~/.fonts
   gsettings set org.gnome.desktop.interface font-name 'Inter 11'
   ```

   The Posy cursor is vendored in `.icons/Posy_Cursor/` and selected by the Umbriel config (`Posy_Cursor`, size 32).

## Validate

```sh
umbriel config validate
noctalia config validate
luciole config validate ~/.config/luciole/config.toml
```

## Notes

- Greeter config is untouched / not managed by this repo.
- No caffeine toggle is configured (no bar widget, control-center shortcut, OSD override, or keybind).
- The Noctalia palette remains its built-in default (no palette file is shipped).
- Nerd Font symbols-only fonts are vendored, but no fontconfig alias/conf is configured for them.
