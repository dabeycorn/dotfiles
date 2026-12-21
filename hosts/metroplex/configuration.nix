{config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../shared
    ];

  networking.hostName = "metroplex";
}
