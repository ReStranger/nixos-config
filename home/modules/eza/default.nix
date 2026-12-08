{
  config,
  lib,
  ...
}:
let
  cfg = config.module.eza;
  inherit (lib) mkEnableOption mkIf;
in
{
  options.module.eza.enable = mkEnableOption "Enable eza module";

  config = mkIf cfg.enable {
    programs.eza = {
      enable = true;
      icons = "auto";
      git = true;
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    programs.zsh.shellAliases = mkIf config.programs.eza.enableZshIntegration {
      llt = "eza -l --tree";
    };
  };
}
