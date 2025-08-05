# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./users.nix
      ./lib/lib.nix
      ./web.nix
      ./pelican.nix
      ./authentik/authentik.nix
      ./netdata.nix
    ];

  # Basic config to ensure garuda-update works
  garuda.managed.config = ./garuda-managed.json;
  # Remove software that we dont need
  garuda.excludes."nixldlibraries".excludeAll = true;

  garuda.performance-tweaks.enable = true;
  garuda.performance-tweaks.cachyos-kernel = true;

  hardware.ksm.enable = true;

  #systemd.oomd.enable = lib.mkOverride 1 false;

  # Networking
  networking.nameservers = [ "1.1.1.1" ];
  networking.defaultGateway = "[FIXME_GATEWAY_HERE]";
  networking.defaultGateway6 = {
    address = "[FIXME_GATEWAY_HERE]";
    interface = "ens3";
  };
  networking.interfaces.ens3.ipv4.addresses = [{
    address = "[FIXME_IP_HERE]";
    prefixLength = 22;
  }];
  networking.interfaces.ens3.ipv6.addresses = [{
    address = "[FIXME_IP_HERE]";
    prefixLength = 64;
  }];
  networking.tempAddresses = "disabled";

  time.timeZone = "[FIXME_LOCALE_HERE]";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  # Enable the XFCE Desktop Environment.
  services.xserver.displayManager.startx.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  environment.xfce.excludePackages = [ pkgs.xfce.xfce4-screensaver ];

  # Remote desktop
  services.xrdp = {
    enable = true;
    openFirewall = true;
    defaultWindowManager = "startxfce4";
    extraConfDirCommands = ''
      substituteInPlace $out/sesman.ini \
        --replace KillDisconnected=false KillDisconnected=true \
        --replace DisconnectedTimeLimit=0 DisconnectedTimeLimit=300
    '';
  };


  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "at";
    variant = "";
  };

  services.pipewire = {
    enable = true;
    audio.enable = true;
    pulse.enable = true;
    alsa.support32Bit = true;
    alsa.enable = true;
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    kdePackages.kate
    dbeaver-bin
  ];
  programs.firefox.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Enable docker
  virtualisation.docker.enable = true;

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "24.11"; # Did you read the comment?
}
