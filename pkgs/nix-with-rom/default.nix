{
  lib,
  rom,
  nix,
  writeShellScriptBin,
}:
(writeShellScriptBin "nix" ''
  case "$1" in
    build)
      export PATH=${lib.makeBinPath [ nix ]}:$PATH
      exec ${lib.getExe rom} build -- "''${@:2}"
      ;;
    print-dev-env)
      export PATH=${lib.makeBinPath [ nix ]}:$PATH
      exec ${lib.getExe rom} print-dev-env "''${@:2}"
      ;;
    *)
      exec ${lib.getExe nix} "$@"
      ;;
  esac
'').overrideAttrs
  (old: {
    pname = "nix-with-rom";
    inherit (nix) version;
    meta = old.meta // {
      description = "Nix CLI wrapper that routes build and print-dev-env through rom";
      maintainers = with lib.maintainers; [ ReStranger ];
      inherit (rom.meta) platforms;
    };
  })
