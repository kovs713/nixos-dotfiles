{
  pkgs,
  nixpkgsSource,
  nightlyNeovim,
  ...
}:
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

  package = nightlyNeovim;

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
