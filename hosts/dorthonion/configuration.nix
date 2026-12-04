# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, unstable, lib, mainUser, allowedHosts, ... }:
{
  imports =
    [
      ./hardware-configuration.nix
      ./virtualisation.nix
      ./containerisation.nix
      ./features.nix
      ./work.nix
      ../common/modules/networking
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "dorthonion"; # Define your hostname.
  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  modules.networking.testingTools = true;

  age.secrets.wg-private = {
    file = ../../secrets/wg-dorthonion-private.age;
  };

  networking.wg-quick.interfaces.wg0 = {
    address = [ "10.0.0.2/24" ]; # address is defined inside opnsense wireguard peers
    privateKeyFile = config.age.secrets.wg-private.path;
    autostart = false;
    
    peers = [
      {
        publicKey = "QQ3LpJXa3C0FhAIit1BH0vtfRs4QKJVzNQ+cQ9oCOHk=";
        allowedIPs = [ "192.168.1.0/24" "10.0.0.0/24" ];
        endpoint = "vpn.esgalmar.net:51820";
        persistentKeepalive = 25;
      }
    ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Tbilisi";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  nixpkgs.config.permittedInsecurePackages = [
    "ventoy-1.1.18"
  ];

  environment.systemPackages = with pkgs; [
    pulseaudio
    wget
    ntfs3g
    kitty
    librewolf
    util-linux
    ventoy-full
    udisks
    nvtopPackages.full
    smartmontools
    hwloc
    jq
    tree
    unzip
    fastfetch
    ranger
    bat
    stow
    inotify-tools
    jqp
    usbutils
    bat
    brightnessctl
    killall
    playerctl
    onefetch
    parted
    lsof
    file
    dos2unix
    audacious
    iotop
    keymapp
    pciutils
    pinta
    speedtest-cli
    libnotify
    f3d
    lm_sensors

    amdgpu_top
    nethogs

    usbutils
    glib
    android-file-transfer
    tree
    virt-viewer

    dmidecode
    lshw
    i2c-tools

    furmark
    zrok
    freecad
    discord
  ];

  hardware.bluetooth.enable = true; # enables support for Bluetooth
  hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth controller on boot

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.pathsToLink = [ "/share/bash-completion" ];
  
  programs = {
    firefox.enable = true;
    dconf.enable = true;
    coolercontrol.enable = true;
    corectrl.enable = true;
  };
  boot.kernelModules = [ "nct6775" "coretemp" ]; # this for coolercontrol

  boot.kernelParams = [ 
    "amdgpu.ppfeaturemask=0xffffffff" # for corectrl
  ];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      mesa
    ];
  };

  services.gvfs.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
  };
  networking.firewall.allowedTCPPorts = [ 22 ];

  users.users.${mainUser} = {
    openssh.authorizedKeys.keys = allowedHosts;
  };

  # smb stuff to share directory to windows host
  # this should be refactored under virtualization stuff
  services.samba = {
    enable = true;
    nmbd.enable = false;
    winbindd.enable = false;

    settings = {
      global = {
        "server min protocol" = "SMB3";
        "hosts allow" = "192.168.122. 127.0.0.1";
        "hosts deny" = "0.0.0.0/0";
        "map to guest" = "Bad User";
        "load printers" = "no";
        "disable spoolss" = "yes";
      };

      vmshare = {
        path = "${config.users.users.${mainUser}.home}/virtShare";
        "read only" = "no";
        "force user" = mainUser;
        "force group" = "users";
        "create mask" = "0644";
        "directory mask" = "0755";
        "guest ok" = "yes";
        "guest only" = "yes";
      };
    };
  };

# SMB reachable only from the libvirt NAT bridge
  networking.firewall.interfaces.virbr0.allowedTCPPorts = [ 445 ];

  systemd.tmpfiles.rules = [ "d ${config.users.users.${mainUser}.home}/virtShare 0755 ${mainUser} users -" ];

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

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
  system.stateVersion = "24.11"; # Did you read the comment?
}
