# Modules

Each module mirrors `$HOME`, and Home Manager links it into place.
Adding a new one:

```sh
mkdir -p mytool/.config/mytool
mv ~/.config/mytool/* mytool/.config/mytool/
```

Then add a `fromModule "mytool" [ ".config/mytool" ]` entry to
[nix/links.nix](https://github.com/Nishanth-Gobi/Dotfiles/blob/main/nix/links.nix)
and rebuild. Link the whole directory unless the app writes runtime state
into it; then list the tracked files individually.

## Live module pages

Module pages embed live config via the `pymdownx.snippets` extension —
edit a config file, push, the site auto-updates. No duplication.
