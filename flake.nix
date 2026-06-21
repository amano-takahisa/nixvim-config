{
  description = "takahisa's personal Nixvim configuration, usable standalone (nix run) or as a home-manager module";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nixvim, ... }:
    let
      # The shared Nixvim configuration (nixvim-level modules under ./modules).
      # Consumed both by makeNixvimWithModule (standalone package) and by the
      # home-manager module below.
      nixvimModule = ./modules;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system:
          f {
            inherit system;
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };
          });
    in
    {
      # Standalone, self-contained Neovim. `nix run github:amano-takahisa/nixvim-config`
      packages = forAllSystems ({ system, pkgs }: {
        default = nixvim.legacyPackages.${system}.makeNixvimWithModule {
          inherit pkgs;
          module = { imports = [ nixvimModule ]; };
        };
      });

      apps = forAllSystems ({ system, ... }: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/nvim";
        };
      });

      # Home-manager module. Import this from another flake's home-manager
      # configuration to get the same Nixvim installed declaratively.
      # Bundles nixvim's own home-manager module so consumers only import this one.
      homeModules.default = {
        imports = [ nixvim.homeModules.nixvim ];
        programs.nixvim = {
          enable = true;
          defaultEditor = true;
          imports = [ nixvimModule ];
        };
      };

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixpkgs-fmt);
    };
}
