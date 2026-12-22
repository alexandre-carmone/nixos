{
  description = "Nix config for an astrophoto computer";

  inputs = {
    nixpkgs.url = "github:alexandre-carmone/nixpkgs/acb24ea29e3b03793886310cef904d4602990acd";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    junos = {
      url = "github:alexandre-carmone/Junos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
    };
    catppuccin.url = "github:catppuccin/nix/release-26.05";
    # Official Claude Desktop Linux beta, repackaged from Anthropic's .deb.
    # Not in nixpkgs. Tracks upstream automatically; `just update-input claude-desktop`.
    claude-desktop = {
      url = "github:poeck/claude-desktop-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # KStars sources, built by modules/kstars.nix in place of the nixpkgs
    # release. Points at the GitHub fork (public), fetched as a tarball, so
    # every host builds it without a local checkout or SSH key.
    # `just kstars` after each push there.
    # To test unpushed commits, override it for one build:
    #   --override-input kstars git+file:///home/alexandre/Projects/kstars
    kstars = {
      url = "github:alexandre-carmone/kstars/3d27d542b8d9fa9c7ac224edb2926568fb5776f2";
      flake = false;
    };
    # OST: package and NixOS module (services.ostserver) from the flake
    # in the local checkout. Uncommitted changes to tracked files are
    # included. While that tree is dirty the input stays out of
    # flake.lock and every build reads the checkout as it is. Once it is
    # clean the lock pins a commit: `nix flake update ost-src` to move.
    ost-src = {
      url = "git+file:///home/alexandre/Projects/OST";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, catppuccin, ... }@inputs:
  let
    # Builds a host with one theme.
    # Both args reach the modules through specialArgs.
    # `theme` picks the preset in modules/theme.nix.
    # `host` is the name of the light output. modules/darkman.nix uses it to
    # switch between `host` and `host-dark` on the hosts that import it.
    mkThemedHost = host: theme: nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs theme host; };
      modules = [
        ./hosts/${host}/configuration.nix
        home-manager.nixosModules.home-manager
        catppuccin.nixosModules.catppuccin
      ];
    };
  in
  {
    nixosConfigurations.astronix = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      # The rig is dark only. No darkman here.
      # modules/desktop-plasma.nix forces Breeze Dark.
      # This picks the matching Catppuccin flavor (mocha) in modules/home.nix.
      specialArgs = { inherit inputs; theme = "dark"; };
      modules = [
        ./hosts/astronix/configuration.nix
        home-manager.nixosModules.home-manager
        catppuccin.nixosModules.catppuccin
        inputs.junos.nixosModules.default
        inputs.ost-src.nixosModules.default
      ];
    };

    # The workstation. Light only, no darkman.
    nixosConfigurations.dev = mkThemedHost "dev" "light";

    # The gaming desktop has a light and a dark output.
    # They differ in Catppuccin flavor and desktop color scheme.
    # darkman switches between them at sunrise and sunset.
    nixosConfigurations.gamix = mkThemedHost "gamix" "light";
    nixosConfigurations.gamix-dark = mkThemedHost "gamix" "dark";
  };
}
