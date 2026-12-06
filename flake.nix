{
  description = "Nixos configuration & dotfiles";

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      nixvim = inputs.nixvim.legacyPackages.${system}.makeNixvimWithModule {
        module = import ./packages/nixvim/config {
          inherit pkgs;
          nixpkgsSource = inputs.nixpkgs.outPath;
        };
      };

      x = pkgs.buildGoModule {
        pname = "x";
        version = "0.3.0";

        src = ./packages/x;
        vendorHash = null;

        ldflags = [
          "-s"
          "-w"
        ];
      };

      mkHost =
        {
          hostname,
          variant,
        }:
        let
          target = "${hostname}-${variant}";

          specialArgs = {
            inherit
              system
              hostname
              variant

              nixvim
              x

              inputs
              ;
          };
        in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;

          modules = [
            {
              nixpkgs.config.allowUnfree = true;
              nixpkgs.overlays = [
                inputs.apple-fonts.overlays.default

                (final: prev: {
                  zen-browser = inputs.zen-browser.packages.${system}.default;
                })
              ];
            }

            ({ config, pkgs, ... }: {
              environment.systemPackages = [ x ];

              environment.etc."x/target".text = target;
            })

            home-manager.nixosModules.home-manager
            ./home

            inputs.nixvim.nixosModules.nixvim
            ./packages/nixvim

            ./modules
            ./hosts/${hostname}
          ];
        };

    in
    {
      packages.${system} = {
        inherit x;
        nvim = nixvim;
      };

      nixosConfigurations = {
        laptop-black = mkHost {
          hostname = "laptop";
          variant = "black";
        };
        laptop-white = mkHost {
          hostname = "laptop";
          variant = "white";
        };
        desktop-black = mkHost {
          hostname = "desktop";
          variant = "black";
        };
        desktop-white = mkHost {
          hostname = "desktop";
          variant = "white";
        };

        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            ./hosts/installer
          ];
        };
      };
    };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    quickshell.url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
    quickshell.inputs.nixpkgs.follows = "nixpkgs";

    nixpkgs-opencode.url = "github:nixos/nixpkgs/nixos-unstable";

    curseforge.url = "github:Adamekka/nur-packages";
    curseforge.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    brave-previews.url = "github:drishal/brave-browser-flake";
    brave-previews.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:nix-community/stylix/master";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    apple-fonts.url = "github:Lyndeno/apple-fonts.nix";
    apple-fonts.inputs.nixpkgs.follows = "nixpkgs";

    hyprland.url = "github:kovs713/Hyprland?ref=feat/omit-capture";
    hyprland.inputs.nixpkgs.follows = "nixpkgs";

    voxtype.url = "github:peteonrails/voxtype/v1.0.1";
    voxtype.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:Mic92/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    zapret-discord-youtube.url = "github:kartavkun/zapret-discord-youtube";
    zapret-discord-youtube.inputs.nixpkgs.follows = "nixpkgs";
  };
}
