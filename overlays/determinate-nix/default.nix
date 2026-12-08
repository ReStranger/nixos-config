{ inputs, ... }:
final: prev:
let
  system = final.stdenv.hostPlatform.system;
  determinateNix = inputs.determinate.inputs.nix.packages.${system}.default or prev.nix;
  withNix = pkg: overrides: pkg.override ({ nix = determinateNix; } // overrides);
in
{
  nurl = withNix prev.nurl { };
  nix-init = withNix prev.nix-init { inherit (final) nurl; };
  nixpkgs-review = withNix prev.nixpkgs-review { };
  nix-update =
    let
      unwrapped = withNix prev.nix-update {
        inherit (final) nixpkgs-review;
      };
    in
    final.symlinkJoin {
      name = "nix-update-${unwrapped.version}";
      paths = [ unwrapped ];
      nativeBuildInputs = [ final.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/nix-update \
          --run ${final.lib.escapeShellArg ''export NIX_CONFIG="''${NIX_CONFIG:+$NIX_CONFIG$'\n'}lazy-trees = false"''}
      '';
      passthru = (unwrapped.passthru or { }) // {
        inherit unwrapped;
      };
      inherit (unwrapped) meta;
    };
  nix-direnv = withNix prev.nix-direnv { };
  nixos-anywhere = withNix prev.nixos-anywhere { };
  nixos-rebuild-ng = withNix prev.nixos-rebuild-ng { };
}
