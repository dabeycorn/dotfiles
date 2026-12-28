{config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../shared
    ];

  networking.hostName = "optimus";

  # ~ GPU
  services.xserver.videoDrivers = [ "modesetting" "nvidia" ];

  hardware.nvidia = {
  	modesetting.enable = true;
    nvidiaSettings = true;
    open = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };

      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:2@0:0:0";
    };
  };
}
