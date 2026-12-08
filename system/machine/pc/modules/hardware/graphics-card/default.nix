{
  pkgs,
  # config,
  ...
}:
{
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        mesa.opencl
      ];
    };
    amdgpu = {
      initrd.enable = true;
      overdrive.enable = true;
    };
  };

  services.xserver.videoDrivers = [
    "amdgpu"
  ];
  environment = {
    systemPackages = [ pkgs.nvtop ];
    variables = {
      RUSTICL_ENABLE = "radeonsi";
      MESA_SHADER_CACHE_MAX_SIZE = "12G";
    };
  };
}
