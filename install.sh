#!/usr/bin/env bash
# Bootstrap dotfiles on a fresh macOS or Linux machine.
# Idempotent: safe to re-run.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

case "$OSTYPE" in
darwin*) OS="macos" ;;
linux*) OS="linux" ;;
*)
  echo "Unsupported OS: $OSTYPE" >&2
  exit 1
  ;;
esac
echo "==> Detected: $OS"

if ! command -v nix >/dev/null 2>&1; then
  echo "==> Installing Nix (Determinate)"
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

echo "==> Updating git submodules"
git -C "$DOTFILES_DIR" submodule update --init --recursive

# Home Manager refuses to replace real files, so a conflict aborts here
# with the offending path instead of silently clobbering it.
if [[ "$OS" == "macos" ]]; then
  echo "==> Applying nix-darwin + home-manager (#mbp)"
  if command -v darwin-rebuild >/dev/null 2>&1; then
    sudo darwin-rebuild switch --flake "$DOTFILES_DIR#mbp"
  else
    sudo nix run nix-darwin -- switch --flake "$DOTFILES_DIR#mbp"
  fi
else
  target="nish@$(uname -m)-linux"
  echo "==> Applying home-manager (#$target)"
  nix run home-manager -- switch --flake "$DOTFILES_DIR#$target"
fi

echo "==> Done. Open new shell or 'exec \$SHELL'."
