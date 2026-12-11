{ pkgs, ... }: {
  module = {
    adb.enable = true;
    boot.enable = true;
    ccache.enable = true;
    locale.enable = true;
    performance.enable = true;
    plymouth.enable = true;
    security = {
      enable = true;
      enableBootOptions = true;
      strictIommu = false;
    };
    sops.enable = true;
    sound.enable = true;
    stylix.enable = true;
    timezone.enable = true;
    tty.enable = true;
    users.enable = true;
    virtualisation = {
      enable = true;
      podman.enable = true;
      libvirtd.enable = true;
    };

    services = {
      bluetooth.enable = true;
      greetd = {
        enable = true;
        frontend = "tui";
      };
      gvfs.enable = true;
      irqbalance.enable = true;
      kmscon.enable = true;
      llama-cpp = {
        enable = true;
        package = pkgs.llama-cpp-rx580;
        extraSettings = {
          models-preset = "/mnt/sda1/llama/llama-models.ini";
          models-dir = "/mnt/sda1/llama/models/";
          models-max = 1;
          sleep-idle-seconds = -1;
        };
      };
      ncro.enable = true;
      network = {
        enable = true;
        wifi.backend = "iwd";
      };
      oo7.enable = true;
      openssh.enable = true;
      opentablet.enable = true;
      polkit.enable = true;
      scx-loader.enable = true;
      earlyoom.enable = true;
      tailscale.enable = true;
      zerotier-one.enable = true;
      zram.enable = true;
    };

    programs = {
      corectrl.enable = true;
      fonts.enable = true;
      gamemode.enable = true;
      gnupg.enable = true;
      home-manager.enable = true;
      hyprland.enable = true;
      nix-helper.enable = true;
      nix-ld.enable = true;
      steam.enable = true;
      systemPackages.enable = true;
      throne.enable = true;
      tmate.enable = true;
      xdg-terminal-exec.enable = true;
      zsh.enable = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/llama-models 0755 restranger users -"
  ];

  systemd.services.llama-cpp.serviceConfig = {
    ReadOnlyPaths = [ "/var/lib/llama-models" ];
    Environment = [
      "GGML_VK_VISIBLE_DEVICES=0"
      "RADV_PERFTEST=nogttspill"
      "GGML_VK_MAX_NODES_PER_SUBMIT=16"
      "GGML_VK_FIRST_SUBMIT_NODES=2"
    ];
  };
}
