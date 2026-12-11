{ pkgs, ... }:
{

  qt.enable = true;
  environment.systemPackages = with pkgs; [

    osu-lazer-bin
    (prismlauncher.override {
      additionalPrograms = [
        glfw3-minecraft
        ffmpeg
      ];
    })
    lunar-client
  ];
}
