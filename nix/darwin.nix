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
  security.pam.services.sudo_local.reattach = true; # Touch ID inside tmux too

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
      "deskflow/tap"
      "nikitabobko/tap"
    ];

    # Formulae that stay in Homebrew for now:
    #  - language runtimes  → later: per-project Nix dev shells
    #  - services / VMs     → Docker stack
    #  - hardware / ssh     → verify YubiKey + FIDO ssh keys before moving
    brews = [
      # runtimes
      "node@22"
      "openjdk@21"
      "gradle"
      # containers & services
      "colima"
      "docker"
      "docker-compose"
      # hardware / security
      "openssh"
      "ykman"
    ];

    # GUI apps — Homebrew's strength.
    casks = [
      "aerospace"
      "android-commandlinetools"
      "bitwarden"
      "blender"
      "claude-code"
      "codex"
      "deskflow/tap/deskflow"
      "discord"
      "helium-browser"
      "homerow"
      "kitty"
      "ladybird"
      "lm-studio"
      "localsend"
      "obsidian"
      "protonvpn"
      "raycast"
      "search-browser"
      "slack"
      "t3-code@nightly"
      "tailscale-app"
      "utm"
      "vlc"
      "zen"
    ];
  };

  # Bookkeeping
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6; # don't change; it's a compatibility marker, not a version to bump
}
