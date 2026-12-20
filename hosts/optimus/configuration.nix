{config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # ~ BOOT
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # ~ NETWORKING
  networking.networkmanager.enable = true;
  networking.hostName = "optimus";

  # enable ssh
  services.openssh.enable = true;

  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # ~ DESKTOP
  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Enable X11
  services.xserver.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.xserver.dpi = 192;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # ~ AUDIO
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ~ GPU
  hardware.graphics.enable = true;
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

  services.switcherooControl.enable = true;

  # ~ VIRTUALIZATION
  # fuck windows
  virtualisation.libvirtd.enable = true;

  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;

    daemon.settings = {
      features.cdi = true;
    };
  };

  # ~ USER
  users.users."lahiru" = {
    isNormalUser = true;
    description = "Dasun Abeykoon";
    extraGroups = [ "networkmanager" "wheel" "docker" "dialout" "kvm"];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # ~ NIX
  nix.settings = {
  	experimental-features = [ "nix-command" "flakes"];
	substituters = [ "https://winapps.cachix.org/" ];
	trusted-public-keys = [ "winapps.cachix.org-1:HI82jWrXZsQRar/PChgIx1unmuEsiQMQq+zt05CD36g=" ];
	trusted-users = [ "lahiru" ];
  };

  nixpkgs.config.allowUnfree = true;

  programs.firefox.enable = true;
  programs.steam = {
        enable = true;
	extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  services.udev.packages = [ pkgs.oversteer ];

  hardware.usb-modeswitch.enable = true;

  environment.systemPackages = 
	  let
		winapps =
			(import (builtins.fetchTarball {
				url = "https://github.com/winapps-org/winapps/archive/main.tar.gz";
				sha256 = "sha256-27VSePY95EoM9Eyd4j6mTjYfwVnFiU3hBYdMQ0Xchf8=";
			}))
			.packages.${pkgs.system};
	  in
	  [
	    winapps.winapps
	    winapps.winapps-launcher
	    pkgs.neovim
	    pkgs.home-manager
	    pkgs.keepassxc # move?
	    pkgs.wget
	    pkgs.git
	    pkgs.gh
	    pkgs.discord
	    pkgs.r2modman
	    pkgs.clock-rs
	    pkgs.archipelago
	    pkgs.vscode
	    pkgs.slack
	    pkgs.obsidian
	    pkgs.kicad
	    pkgs.libclang
	    pkgs.cmake
	    pkgs.pico-sdk
	    pkgs.ninja
	    pkgs.prismlauncher
	    pkgs.mediawriter
	    pkgs.llama-cpp
	    pkgs.typst
	    pkgs.spotify
	    pkgs.direnv
	    pkgs.nix-direnv
	    pkgs.obs-studio
	    pkgs.oversteer
	    pkgs.usb-modeswitch
	    pkgs.git-lfs
	  ];


  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
}
