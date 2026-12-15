# ─────────────────────────────────────────────────────────────────────────────
# LAYER: home-manager  — YOU, the user.
# Rule of thumb: if it would make sense on a Linux box too, it goes here.
# This file has nothing Mac-specific, so you can reuse it on Linux later.
# ─────────────────────────────────────────────────────────────────────────────
{ pkgs, ... }:
{
  imports = [ ./links.nix ];

  # CLI tools moved from Homebrew to Nix.
  # (Homebrew name → nixpkgs name, where they differ.)
  home.packages = with pkgs; [
    bat
    btop
    delta            # brew: git-delta
    fastfetch
    fzf
    gh
    git-filter-repo
    gitleaks
    graphviz
    lazygit
    neovim
    pandoc
    poppler-utils    # brew: poppler (pdftotext, pdfinfo, ...)
    ripgrep
    tmux
    tree
    vhs
    yt-dlp
  ];

  home.stateVersion = "26.05"; # compatibility marker; don't bump casually
}
