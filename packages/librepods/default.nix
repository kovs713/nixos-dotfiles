# librepods: the patched AirPods daemon the panel needs.
#
# nixpkgs carries librepods 0.2.5, which has no state file, no `status` verb,
# none of the `ca:`/`onebud:`/`adaptive:` verbs and no AirPods Pro 3 model map, so
# a panel cannot read it. harveywuk/librepods is the Linux daemon plus those
# patches; its UPSTREAM.md has the fork point and the diff. The source is a
# flake input, so `nix flake update librepods-src` moves the pin in flake.lock.
{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  libpulseaudio,
  openssl,
  qt6,
  src,
}:

stdenv.mkDerivation {
  pname = "librepods";
  version = "unstable";

  inherit src;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    libpulseaudio
    openssl
    qt6.qtbase
    qt6.qtconnectivity
    qt6.qtdeclarative
    qt6.qttools
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" false)
    "-DCMAKE_BUILD_TYPE=Release"
  ];

  meta = {
    description = "AirPods daemon: battery, listening modes, ear detection";
    homepage = "https://github.com/kavishdevar/librepods";
    license = lib.licenses.gpl3Only;
    mainProgram = "librepods";
    platforms = lib.platforms.linux;
  };
}
