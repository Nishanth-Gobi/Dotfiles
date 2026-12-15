# Linux setup

Primary use case: VMs (Debian, Ubuntu, Arch). Tested where noted.

## Bootstrap

```sh
sudo apt-get install -y git zsh   # Debian/Ubuntu
# OR
sudo pacman -S --needed git zsh   # Arch

git clone --recursive https://github.com/Nishanth-Gobi/Dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` installs Nix, then applies the standalone Home Manager
config `#nish@$(uname -m)-linux`: the same CLI packages and dotfile links
as macOS (`nix/home.nix`), without nix-darwin. It assumes the user is
`nish` with home `/home/nish`; edit `flake.nix` for anything else.

CLI tools come from `nix/home.nix`. From the distro you still need
`git`, `zsh`, `curl` and, on a desktop, `kitty`.

## macOS-only modules

`nix/links.nix` links `aerospace` and `raycast` on macOS only.

## Conflicts

Identical behavior to macOS — see [macOS → Run order matters](macos.md#run-order-matters).
