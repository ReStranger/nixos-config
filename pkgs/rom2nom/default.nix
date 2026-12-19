{
  lib,
  rom,
  nix,
  writeShellScriptBin,
  symlinkJoin,
}:
symlinkJoin {
  name = "rom2nom-${rom.version}";
  pname = "rom2nom";
  inherit (rom) version;

  paths = [
    (writeShellScriptBin "nom" ''
      exec ${lib.getExe rom} "$1" -- "''${@:2}"
    '')

    (writeShellScriptBin "nom-shell" ''
      exec ${lib.getExe' nix "nix-shell"} "$@"
    '')
  ];

  meta = {
    description = "Compatibility shim for nix-your-shell to use rom as nom";
    mainProgram = "nom";
    maintainers = with lib.maintainers; [ ReStranger ];
    inherit (rom.meta) platforms;
  };
}
