# macOS setup

Apple Silicon Macs. Tested on macOS 14+.

## One-shot bootstrap

```sh
git clone --recursive https://github.com/Nishanth-Gobi/Dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` will:

1. Install Nix (Determinate) if missing.
2. `git submodule update --init --recursive` for zsh plugins.
3. `darwin-rebuild switch --flake .#mbp` (via `nix run nix-darwin` on first run). That applies
   macOS settings, Homebrew casks, CLI packages and the dotfile links in one step.

## Run order matters

Run `install.sh` **before** launching any app whose config it manages
(Aerospace, Kitty, Zed, etc.). If the app launches first, it creates a
default config in `~/.config/<app>/`. Home Manager refuses to overwrite it
and names the path.

If you hit a conflict, delete (or move out of `~/.config`) the file it names
and re-run `./install.sh`.

## Rebuild after changing the Nix config

Edits to linked config files apply immediately. Only changes under `nix/`
(new links, packages, macOS settings) need a rebuild:

```sh
sudo darwin-rebuild switch --flake ~/dotfiles#mbp
```

## Secrets

Anything machine-specific (API tokens, Java home, Android SDK) goes in
`~/.config/zsh/host.zsh`. That file is gitignored. `.zshrc` sources it
if present, skips silently otherwise.

## Adding packages

CLI tools go in `home.packages` in `nix/home.nix`; GUI apps go in the
`homebrew.casks` list in `nix/darwin.nix`. nix-darwin runs `brew bundle`
for the casks on every rebuild:

```sh
sudo darwin-rebuild switch --flake ~/dotfiles#mbp
```
