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

  package = pkgs.neovim-unwrapped;

  version.enableNixpkgsReleaseCheck = false;
  colorscheme = "brutal-monochrome";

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
