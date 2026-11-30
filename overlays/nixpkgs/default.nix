{ self, ... }:
final: prev:
let
  dir = "${self}/pkgs";
  packageDirs = prev.lib.filterAttrs
    (name: type: type == "directory" && builtins.pathExists "${dir}/${name}/default.nix")
    (builtins.readDir dir);
in
builtins.mapAttrs
  (name: _: final.callPackage "${dir}/${name}" { })
  packageDirs
