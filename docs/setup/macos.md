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

## Packages

Nix owns every installed package; Homebrew is only the installer for
casks and a few formulae.

| What | Where |
| ---- | ----- |
| CLI tool | `home.packages` in `nix/home.nix` |
| GUI app | `homebrew.casks` in `nix/darwin.nix` |
| CLI tool only on Homebrew | `homebrew.brews` in `nix/darwin.nix` |
| Just trying something | `nix shell nixpkgs#<tool>` (nothing installed) |

Add or delete the line, then rebuild:

```sh
sudo darwin-rebuild switch --flake ~/dotfiles#mbp
```

Homebrew cleanup runs in `zap` mode: every rebuild uninstalls anything not
listed, and for casks also deletes the app's settings and data. A manual
`brew install` only lasts until the next rebuild, so add it to the list instead.
