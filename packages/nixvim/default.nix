{ pkgs, inputs, ... }:
{
  programs.nixvim =
    (import ./config {
      inherit pkgs;
      nixpkgsSource = inputs.nixpkgs.outPath;
      nightlyNeovim =
        inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
    })
    // {
      enable = true;
    };
}
