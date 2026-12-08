{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.module.boot;
  inherit (lib) mkEnableOption mkForce mkIf;
in
{
  options.module.boot.enable = mkEnableOption "Enable boot module";
  config = mkIf cfg.enable {
    environment.systemPackages = [ pkgs.sbctl ];

    boot = {
      loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = mkForce false;
      };
      lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = 10;
        autoGenerateKeys.enable = true;
        autoEnrollKeys.enable = true;
      };
    };
  };
}
