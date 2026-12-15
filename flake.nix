# ─────────────────────────────────────────────────────────────────────────────
# LAYER: flake  — the entry point. It does two things only:
#   1. inputs:  WHERE things come from (pinned exactly in flake.lock)
#   2. outputs: WHAT to build — here, one macOS system called "mbp"
# It doesn't configure anything itself; it wires the other two files together.
# ─────────────────────────────────────────────────────────────────────────────
{
  description = "nish's Mac";

  inputs = {
    # nixpkgs: the package repository (like apt's repos)
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # nix-darwin: system-level configuration for macOS
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs"; # use the same nixpkgs as above
    };

    # home-manager: user-level configuration (portable to Linux)
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nix-darwin, home-manager, ... }: {
    # Build with:  sudo darwin-rebuild switch --flake ~/dotfiles#mbp
    darwinConfigurations."mbp" = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit self; };
      modules = [
        # The Mac itself (system layer)
        ./nix/darwin.nix

        # Plug home-manager into nix-darwin, so one rebuild applies both
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;   # reuse the nixpkgs above
          home-manager.useUserPackages = true; # install into /etc/profiles/per-user/nish
          home-manager.users.nish = import ./nix/home.nix; # You (user layer)
        }
      ];
    };

    # Linux VMs: same user layer, no nix-darwin.
    # Build with:  nix run home-manager -- switch --flake ~/dotfiles#nish@$(uname -m)-linux
    homeConfigurations = nixpkgs.lib.genAttrs' [ "x86_64-linux" "aarch64-linux" ] (system:
      nixpkgs.lib.nameValuePair "nish@${system}" (home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        modules = [
          ./nix/home.nix
          { home.username = "nish"; home.homeDirectory = "/home/nish"; }
        ];
      }));
  };
}
