{
  config,
  lib,
  ...
}:
let
  cfg = config.module.services.oo7;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.module.services.oo7 = {
    enable = mkEnableOption "Enable oo7 service";
  };

  config = mkIf cfg.enable {
    services.oo7.enable = true;
    security.pam.services.greetd.oo7.enable = true;
  };
}
