{ pkgs, ... }: {
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };
  };
  services.xserver.videoDrivers = [ "amdgpu" ];

  environment = {
    systemPackages = [ pkgs.nvtop ];
    variables.MESA_SHADER_CACHE_MAX_SIZE = "12G";
  };
}
