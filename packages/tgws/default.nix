{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication rec {
  pname = "tg-ws-proxy";
  version = "1.12.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Flowseal";
    repo = "tg-ws-proxy";
    rev = "v${version}";
    hash = "sha256-tHT4QkUVspH5CI7EU+EqPYX0mKR69Qfmm+yvvpug5SA=";
  };

  build-system = [ python3Packages.hatchling ];

  dependencies = with python3Packages; [
    certifi
    cryptography
    h2
    httpx
  ];

  # headless CLI only; tray deps (customtkinter, pystray) are not needed
  doCheck = false;
  dontCheckRuntimeDeps = true;

  meta = {
    description = "Local MTProto WebSocket proxy for Telegram Desktop";
    homepage = "https://github.com/Flowseal/tg-ws-proxy";
    license = lib.licenses.mit;
    mainProgram = "tg-ws-proxy";
  };
}
