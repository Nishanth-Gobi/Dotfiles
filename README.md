# Dotfiles

Modern, XDG-compliant, modular configuration for macOS (Apple Silicon) and Linux VMs. Built for speed, minimalism, and a clean `$HOME`.

> 📖 **Full docs:** <https://dotfiles.nishanthgobi.com/>
>
> 🧭 **Editor spec:** [`docs/philosophy.md`](docs/philosophy.md) — portable source of truth for `nvim` + `zed` modules.

## Architecture

Each tool is a module laid out as `<tool>/.config/<tool>/...`, mirroring
`$HOME`. [Home Manager](https://github.com/nix-community/home-manager)
symlinks each module's files into `$HOME` (see [`nix/links.nix`](nix/links.nix)),
keeping `$HOME` tidy and configs colocated under `$XDG_CONFIG_HOME`. The links
point straight at this repo, so edits apply without a rebuild.

The flake ([`flake.nix`](flake.nix)) wires three layers:

- `nix/darwin.nix`: the Mac (system settings, Homebrew casks)
- `nix/home.nix`: the user (CLI packages, portable to Linux)
- `nix/links.nix`: the dotfile symlinks

## Quick start

```sh
git clone --recursive git@github.com:Nishanth-Gobi/Dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` installs Nix if missing, initializes zsh-plugin submodules,
then applies the flake: `darwin-rebuild switch --flake .#mbp` on macOS,
standalone Home Manager (`#nish@<arch>-linux`) on Linux. See the
[Linux setup page](https://dotfiles.nishanthgobi.com/setup/linux/).

## Modules

| Module     | Purpose                                  | Scope    |
| ---------- | ---------------------------------------- | -------- |
| home       | `$HOME` entry points (`.zshenv`, etc.)   | both     |
| zsh        | Shell, aliases, prompt, plugins          | both     |
| git        | Personal git config + `includeIf` work (not linked yet) | both |
| nvim       | LazyVim-based editor                     | both     |
| kitty      | Terminal emulator                        | both     |
| tmux       | Terminal multiplexer                     | both     |
| zed        | Zed editor settings + keymaps            | both     |
| btop       | System monitor                           | both     |
| fastfetch  | System info on shell startup             | both     |
| lazygit    | Git TUI                                  | both     |
| aws        | AWS CLI config (dummy creds, not linked) | both     |
| claude     | Global Claude Code config + skills       | both     |
| assets     | Wallpapers, terminal art, ASCII          | both     |
| aerospace  | Tiling window manager                    | macOS    |
| raycast    | Launcher config export                   | macOS    |

## Secrets & machine-specific config

Anything that varies per machine (API tokens, Java home, Android SDK):
`~/.config/zsh/host.zsh`. Sourced by `.zshrc` if present, silently
skipped otherwise. Gitignored, never tracked.

Work git identity: `~/.config/git/work.local`. Auto-loaded by `includeIf`
for any repo under `~/work/`. Also machine-local. See the
[git module page](https://dotfiles.nishanthgobi.com/modules/git/)
for the full pattern.

## Maintenance

```sh
# Add a new module
mkdir -p mytool/.config/mytool
mv ~/.config/mytool/* mytool/.config/mytool/
# add a fromModule "mytool" [ ... ] entry to nix/links.nix, then:
sudo darwin-rebuild switch --flake ~/dotfiles#mbp

# Update zsh plugin submodules
git submodule update --remote --merge

# Add a package: CLI tools in nix/home.nix, GUI apps (casks) in nix/darwin.nix, then:
sudo darwin-rebuild switch --flake ~/dotfiles#mbp
```

## Local docs preview

```sh
python3 -m venv .venv-docs
.venv-docs/bin/pip install -r requirements-docs.txt
.venv-docs/bin/mkdocs serve   # http://127.0.0.1:8000/
```
