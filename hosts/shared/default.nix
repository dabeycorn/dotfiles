{ config, pkgs, inputs, ... }:
let
  python-packages = ps : with ps; [
    numpy
    conda
  ];
in
{
  boot.loader = {
    systemd-boot = true;

    efi.canTouchEfiVariables = true;
    enableContainers = true;
  };

  networking = {
    networkmanager.enable = true;
  };
  
  services = {
    # KDE Desktop Env
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;

    # audio
    pulseaudio.enable = false;
    rtkit.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # bluetooth
    blueman.enable = true;

    # X11
    xserver.enable = true;
    xserver.dpi = 192;
    xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # ssh
    openssh.enable = true;

    # printing with CUPS
    printing.enable = true;

    udev.packages = [
      # sim wheel
      pkgs.oversteer
      # andriod emu
      pkgs.andriod-udev-rules
    ];
  };

  hardware = {
    graphics.enable = true;
    opengl.enable = true;
    usb-modeswitch.enable = true;

    bluetooth = {
      enable = true;
      settings.General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
      };
      powerOnBoot = false;
    };
  };

  time.timeZone = "America/New_York";

  # internationalisation & localization
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    }
  };

  # fuck windows
  virtualisation = {
    libvirtd.enable = true;

    docker = {
      enable = true;
      enableOnBoot = true;

      daemon.settings = {
        features.cdi = true;
      };
    };
  };

  users.users."lahiru" = {
    isNormalUser = true;
    description = "Dasun Abeykoon";
    extraGroups = [ "networkmanager" "wheel" "docker" "dialout" "kvm" "adbusers"];
    packages = with pkgs; [ ];
  };

  nixpkgs.config.allowUnfree = true;

  programs = {
    firefox.enable = true;

    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    # Andriod Debug Bridge
    adb.enable = true; 
  };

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
        pkgs.home-manager

        pkgs.git
        pkgs.git-lfs
        pkgs.gh

        pkgs.wget
        pkgs.clock-rs

        pkgs.libclang
        pkgs.cmake
        pkgs.ninja
        pkgs.pico-sdk
        pkgs.direnv
        pkgs.nix-direnv
        pkgs.typst
        pkgs.llama-cpp
        pkgs.usb-modeswitch
        (pkgs.python311.withPackages python-packages)

        pkgs.vscode
        pkgs.neovim

        pkgs.obsidian
        pkgs.spotify
        pkgs.discord
        pkgs.slack
        pkgs.r2modman
        pkgs.archipelago
        pkgs.kicad
        pkgs.prismlauncher
        pkgs.keepassxc
        pkgs.mediawriter
        pkgs.obs-studio
        pkgs.oversteer

        winapps.winapps
        winapps.winapps-launcher
      ];

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes"];
      substituters = [ 
        "https://winapps.cachix.org/" 
        "https://nix-gaming.cachix.org"
      ];
      trusted-public-keys = [ 
        "winapps.cachix.org-1:HI82jWrXZsQRar/PChgIx1unmuEsiQMQq+zt05CD36g="
        "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4=" 
      ];
      trusted-users = [ "lahiru" ];
      auto-optimise-store = true;
      warn-dirty = true;
    };

    gc = {
      automatic = true;
      options = "--delete-older-than 5d"
    };

    optimise.automatic = true;
  };

  system = {
    copySystemConfiguration = false;

    # This option defines the first version of NixOS you have installed on this particular machine, # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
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
    stateVersion = "26.05"; # Did you read the comment?
  }
}
