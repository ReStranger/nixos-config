{
  lib,
  pkgs,
  config,
  username,
  ...
}:
let
  cfg = config.module.programs.steam;
  inherit (lib)
    mkEnableOption
    mkIf
    ;
in
{
  options.module.programs.steam.enable = mkEnableOption "Enable steam client";

  config = mkIf cfg.enable {
    programs.steam = {
      enable = true;
      package =
        if config.home-manager.users.${username}.module.millennium.enable then
          pkgs.steamWithMillennium
        else
          pkgs.steam;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
        proton-cachyos-bin
      ];
    };
  };
}
