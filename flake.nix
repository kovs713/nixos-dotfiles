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
          nightlyNeovim = inputs.neovim-nightly-overlay.packages.${system}.default;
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
          i3 ? false,
        }:
        let
          target = "${hostname}-${if i3 then "i3" else variant}";

          specialArgs = {
            inherit
              system
              hostname
              variant
              i3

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
                (final: prev: {
                  zen-browser = inputs.zen-browser.packages.${system}.default;
                })
                inputs.brave-previews.overlays.default
                # brave-previews still reads the deprecated xorg.libxcb alias
                (final: prev: {
                  xorg = prev.xorg // {
                    libxcb = prev.libxcb;
                  };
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
        laptop-i3 = mkHost {
          hostname = "laptop";
          variant = "black";
          i3 = true;
        };
        desktop-i3 = mkHost {
          hostname = "desktop";
          variant = "black";
          i3 = true;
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

    artcraft.url = "github:ipeglin/artcraft-nix";
    artcraft.inputs.nixpkgs.follows = "nixpkgs";

    curseforge.url = "github:Adamekka/nur-packages";
    curseforge.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    neovim-nightly-overlay.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    brave-previews.url = "github:drishal/brave-browser-flake";
    brave-previews.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:nix-community/stylix/master";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    hyprland.url = "github:kovs713/Hyprland?ref=feat/omit-capture";
    hyprland.inputs.nixpkgs.follows = "nixpkgs";

    hyprland-plugins.url = "github:hyprwm/hyprland-plugins/2e03a09a92ba8b0adcd2840a69d84ffc2174b886";
    hyprland-plugins.inputs.hyprland.follows = "hyprland";

    voxtype.url = "github:peteonrails/voxtype/v1.0.1";
    voxtype.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:Mic92/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    zapret-discord-youtube.url = "github:kartavkun/zapret-discord-youtube";
    zapret-discord-youtube.inputs.nixpkgs.follows = "nixpkgs";
  };
}
