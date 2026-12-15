# ─────────────────────────────────────────────────────────────────────────────
# LAYER: nix-darwin  — the MACHINE.
# Rule of thumb: if it only makes sense on a Mac, it goes here.
#   macOS settings, system services, Homebrew (GUI apps + leftovers), sudo/PAM.
# ─────────────────────────────────────────────────────────────────────────────
{ pkgs, self, ... }:
{
  # Determinate already manages Nix itself, so nix-darwin must not.
  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin"; # Apple Silicon

  # The user that user-specific settings (Homebrew, defaults) apply to.
  system.primaryUser = "nish";
  users.users.nish.home = "/Users/nish";

  # Use Touch ID for sudo — a small, visible proof that nix-darwin
  # is configuring the system, not just installing packages.
  security.pam.services.sudo_local.touchIdAuth = true;

  # macOS settings (`defaults write` under the hood). Uncomment to try.
  # system.defaults.dock.autohide = true;
  # system.defaults.finder.AppleShowAllExtensions = true;
  # system.defaults.NSGlobalDomain.KeyRepeat = 2;

  # Optional: replace the "Administrators-MacBook-Pro-2" hostname.
  # networking.hostName = "nish-mbp";
  # networking.computerName = "nish's MacBook Pro";

  # ── Homebrew, managed declaratively ───────────────────────────────────────
  # nix-darwin runs `brew bundle` for you on every rebuild.
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false; # don't `brew update` on every rebuild
      upgrade = false;    # don't upgrade on every rebuild
      cleanup = "none";   # SAFE MODE: never uninstall anything not listed.
                          # Switch to "zap" once this list is complete.
    };

    taps = [
      "nikitabobko/tap"
      "oven-sh/bun"
      "tesslio/tap"
    ];

    # Formulae that stay in Homebrew for now:
    #  - language runtimes  → later: per-project Nix dev shells
    #  - services / VMs     → Docker stack, Ollama
    #  - hardware / ssh     → verify YubiKey + FIDO ssh keys before moving
    #  - unknown to nixpkgs → herdr
    brews = [
      # runtimes
      "node@20"
      "node@22"
      "python@3.12"
      "openjdk@21"
      "gradle"
      "ghcup"
      "oven-sh/bun/bun"
      # containers & services
      "colima"
      "docker"
      "docker-compose"
      "ollama"
      # hardware / security
      "openssh"
      "ykman"
      # other
      "herdr"
    ];

    # GUI apps — Homebrew's strength.
    casks = [
      "aerospace"
      "android-commandlinetools"
      "bitwarden"
      "blender"
      "bruno"
      "claude-code"
      "codex"
      "codex-app"
      "discord"
      "google-chrome"
      "helium-browser"
      "homerow"
      "kitty"
      "lm-studio"
      "localsend"
      "ngrok"
      "nordvpn"
      "obsidian"
      "pinta"
      "protonvpn"
      "raycast"
      "slack"
      "superset"
      "t3-code@nightly"
      "tablecruncher"
      "tailscale-app"
      "utm"
      "vlc"
      "zed"
      "zen"
    ];
  };

  # Bookkeeping
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6; # don't change; it's a compatibility marker, not a version to bump
}
