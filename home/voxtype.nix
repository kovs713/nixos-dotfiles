{
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
let
  voxtype = inputs.voxtype.packages.${system};
  # shortcut: upstream 1.0.1 omits SQLite, remove once upstream adds it.
  withSqlite =
    pkg:
    pkg.overrideAttrs (old: {
      buildInputs = old.buildInputs ++ [ pkgs.sqlite ];
    });
  vulkan = voxtype.vulkan.overrideAttrs {
    paths = [ (withSqlite voxtype.voxtype-vulkan-unwrapped) ];
  };
in
{
  home.packages = [
    vulkan
    (withSqlite voxtype.osd-gtk4)
  ];

  home.activation.voxtypeConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dest="$HOME/.config/voxtype/config.toml"

    if [ ! -e "$dest" ]; then
      mkdir -p "$(dirname "$dest")"
      install -Dm644 ${vulkan}/share/voxtype/default-config.toml "$dest"
    fi
  '';

  systemd.user.services.voxtype = {
    Service.ExecStart = "${lib.getExe vulkan} daemon";
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
