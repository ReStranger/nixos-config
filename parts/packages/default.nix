{ self, ... }: {
  perSystem = { pkgs, ... }:
    let
      packageDirs = pkgs.lib.filterAttrs
        (name: type: type == "directory" && builtins.pathExists "${self}/pkgs/${name}/default.nix")
        (builtins.readDir "${self}/pkgs");
    in
    {
      packages = pkgs.lib.genAttrs
        (builtins.attrNames packageDirs)
        (name: pkgs.${name});
    };
}
