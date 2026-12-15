{ config, lib, pkgs, ... }:
let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;
  fromModule = module: paths:
    lib.genAttrs paths (path: { source = link "${dotfiles}/${module}/${path}"; });
in
{
  # Live symlinks into ~/dotfiles: edits apply immediately, no rebuild needed.
  # Each module mirrors $HOME, so a path here is both the target and its place in the module.
  # Directories that hold runtime state (zsh history, zed prompts, raycast extensions)
  # get per-file links; everything else links the whole directory.
  home.file = lib.mkMerge [
    (fromModule "home" [ ".zshenv" ".hushlogin" ])
    (fromModule "zsh" [
      ".config/zsh/.zshrc"
      ".config/zsh/zsh-aliases"
      ".config/zsh/host.zsh"
      ".config/zsh/plugins/fzf-tab"
      ".config/zsh/plugins/gitstatus"
      ".config/zsh/plugins/zsh-autosuggestions"
      ".config/zsh/plugins/zsh-syntax-highlighting"
    ])
    (fromModule "assets" [
      ".config/zsh/ascii"
      "Pictures/TerminalArt/jpgs"
      "Pictures/TerminalArt/pngs"
      "Pictures/Wallpapers"
    ])
    (fromModule "kitty" [ ".config/kitty/kitty.conf" ])
    (fromModule "nvim" [
      ".config/nvim/init.lua"
      ".config/nvim/lazy-lock.json"
      ".config/nvim/lazyvim.json"
      ".config/nvim/stylua.toml"
      ".config/nvim/lua"
    ])
    (fromModule "btop" [ ".config/btop/btop.conf" ])
    (fromModule "fastfetch" [ ".config/fastfetch" ])
    (fromModule "zed" [
      ".config/zed/keymap.json"
      ".config/zed/settings.json"
      ".config/zed/tasks.json"
    ])
    (fromModule "lazygit" [ ".config/lazygit/config.yml" ])
    (fromModule "tmux" [ ".config/tmux" ])
    (fromModule "colima" [ ".colima/default/colima.yaml" ])
    (fromModule "claude" [
      ".claude/CLAUDE.md"
      ".claude/settings.json"
      ".claude/skills/caveman"
      ".claude/skills/find-skills"
      ".claude/skills/grill-me"
      ".claude/skills/grill-with-docs"
      ".claude/skills/handoff"
    ])
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (lib.mkMerge [
      (fromModule "aerospace" [ ".config/aerospace" ])
      (fromModule "raycast" [ ".config/raycast/Raycast 2025-01-24 20.21.44.rayconfig" ])
    ]))
  ];
}
