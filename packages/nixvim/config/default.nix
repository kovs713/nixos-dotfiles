{ pkgs, nixpkgsSource, ... }:
{
  imports = [
    ./options.nix
    ./ftplugin.nix
    ./keymaps.nix
    ./autocmds.nix
    ./plugins.nix
    ./lsp.nix
    ./lua.nix
  ];

  nixpkgs.source = nixpkgsSource;

  package = pkgs.neovim-unwrapped.overrideAttrs (old: {
    version = "0.12.6";
    src = old.src.override {
      tag = "v0.12.6";
      hash = "sha256-lK1gbJyESMN3C/i8cyPFzzlJDYZHzEXugGhCwPVEbNk=";
    };
    # shortcut: pinned 0.12.6 tests expect old bundled markdown grammar, drop pin to re-enable
    doCheck = false;
    # nixpkgs wrapper expects the 0.13 desktop entry name
    postInstall = (old.postInstall or "") + ''
      ln -s nvim.desktop $out/share/applications/org.neovim.nvim.desktop
    '';
  });

  version.enableNixpkgsReleaseCheck = false;
  colorscheme = "monochrome";

  # The i3 profile exports its exact Gruber Darker theme; other profiles keep
  # the monochrome scheme.
  extraConfigLuaPost = ''
    local scheme = vim.env.NVIM_COLORSCHEME
    if scheme and scheme ~= "" then vim.cmd.colorscheme(scheme) end
  '';

  viAlias = true;
  vimAlias = true;
  withRuby = false;
  withPython3 = true;
  withNodeJs = true;
  extraPackages = [ pkgs.mermaid-cli ];
}
