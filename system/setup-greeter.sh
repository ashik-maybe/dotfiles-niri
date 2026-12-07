#!/usr/bin/env bash
set -euo pipefail

# Run from the repo root: ./system/setup-greeter.sh
# Installs the Noctalia greeter config template to /var/lib/noctalia-greeter/greeter.toml

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$REPO_ROOT/system/noctalia-greeter/greeter.toml"
TARGET="/var/lib/noctalia-greeter/greeter.toml"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Template not found: $TEMPLATE" >&2
  exit 1
fi

if ! command -v noctalia-greeter-apply-appearance >/dev/null 2>&1; then
  echo "noctalia-greeter-apply-appearance not found. Install noctalia-greeter first." >&2
  exit 1
fi

echo "Initializing greeter state..."
sudo noctalia-greeter-apply-appearance --setup-system

GREETER_USER="$(sudo noctalia-greeter-apply-appearance --print-greeter-user)"
GREETER_GROUP="$(id -gn "$GREETER_USER")"

if sudo test -f "$TARGET"; then
  BACKUP="$TARGET.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backing up existing config to $BACKUP"
  sudo cp -a "$TARGET" "$BACKUP"
fi

echo "Installing greeter config for $GREETER_USER:$GREETER_GROUP..."
sudo install -m 0644 -o "$GREETER_USER" -g "$GREETER_GROUP" "$TEMPLATE" "$TARGET"

echo "Done."
echo "Next: ensure /etc/greetd/config.toml uses noctalia-greeter-session, then restart greetd from a TTY:"
echo "  sudo systemctl restart greetd"
