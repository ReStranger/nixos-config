{
  config,
  lib,
  ...
}:
let
  cfg = config.module.services.ncro;
  inherit (lib) mkEnableOption mkIf mkOption;
  inherit (lib.types) port;
in
{
  options.module.services.ncro = {
    enable = mkEnableOption "Enable ncro service";

    port = mkOption {
      type = port;
      default = 44444;
      description = "Local ncro listen port";
    };
  };

  config = mkIf cfg.enable {
    services.ncro = {
      enable = true;
      addUpstreamPublicKeys = true;
      settings = {
        server.listen = "127.0.0.1:${toString cfg.port}";
        cache = {
          ttl = "6h";
          negative_ttl = "3m";
          latency_alpha = 0.3;

          mass_query = {
            max_concurrent_races = 128;
            per_upstream_max_inflight = 64;
            in_memory_negative_ttl = "5s";
            upstream_cooldown = "15s";
          };
        };
        upstreams = [
          {
            url = "https://mirror.yandex.ru/nixos";
            priority = 10;
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            url = "https://nix-community.cachix.org";
            priority = 20;
            public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
          }
          {
            url = "https://hyprland.cachix.org";
            public_key = "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
            filters = [
              {
                action = "allow";
                field = "name";
                pattern = "aquamarine*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprcursor*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprgraphics*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprland*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprlang*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprtoolkit*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprutils*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprwayland-scanner*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "hyprwire*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "xdg-desktop-portal-hyprland*";
              }
            ];
          }
          {
            url = "https://ghostty.cachix.org";
            public_key = "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns=";
            filters = [
              {
                action = "allow";
                field = "name";
                pattern = "ghostty*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "libghostty-vt*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "iterm2_themes*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "zig-packages*";
              }
            ];
          }
          {
            url = "https://anyrun.cachix.org";
            public_key = "anyrun.cachix.org-1:pqBobmOjI7nKlsUMV25u9QHa9btJK65/C8vnO3p346s=";
          }
          {
            url = "https://ayugram-desktop.cachix.org";
            public_key = "ayugram-desktop.cachix.org-1:AZ5EqHrJsAKL5YkZYLPEsb1FdD9QlypUwQ0REcJftgA=";
            public_keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
            ];
            filters = [
              {
                action = "allow";
                field = "name";
                pattern = "ayugram-desktop*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "tg_owt*";
              }
              {
                action = "allow";
                field = "name";
                pattern = "source";
              }
            ];
          }
          {
            url = "https://install.determinate.systems";
          }
          {
            url = "https://re-cache.cachix.org";
            public_key = "re-cache.cachix.org-1:zIzN9Bp2Lwpt5qMc5XReiFsgSx6G4+wZMy9UHCDJ4X4=";
            public_keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            ];
          }
          {
            url = "https://cache.lantian.pub/lantian";
            public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
          }
        ];
        fallback_cache = {
          enabled = true;
          url = "https://cache.nixos.org";
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        };
        logging.timestamps = false;
      };
    };
  };
}
