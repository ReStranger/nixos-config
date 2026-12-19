_:
final: prev:
let
  inherit (final.lib) getExe;
in
{
  nixos-anywhere = prev.nixos-anywhere.override { nix = final.nix-with-rom; };

  nix-direnv = prev.nix-direnv.overrideAttrs (old: {
    installPhase = (old.installPhase or "") + ''
      substituteInPlace $out/share/nix-direnv/direnvrc \
        --replace-fail '_nix_direnv_nix=$(command -v nix)' \
          '_nix_direnv_nix=${getExe final.nix-with-rom}'
    '';
  });
}
