# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, unstable, mainUser, allowedHosts, ... }:
{
  imports =
    [
      ./hardware-configuration.nix
      ./virtualisation.nix
      ./containerisation.nix
      ./features.nix
      ./work.nix
      ../common/modules/syncthing
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "parthGalen"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  age.secrets.wg-private = {
    file = ../../secrets/wg-parthgalen-private.age;
  };

  networking.wg-quick.interfaces.wg0 = {
    address = [ "10.0.0.3/24" ]; # address is defined inside opnsense wireguard peers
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

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  services.logind.settings.Login.HandleLidSwitch = "ignore";

  services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
  };
  networking.firewall.allowedTCPPorts = [ 22 ];

  users.users.${mainUser} = {
    openssh.authorizedKeys.keys = allowedHosts;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;
  };

  hardware.bluetooth.enable = true; # enables support for Bluetooth
  hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth controller on boot
  hardware.acpilight.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.pathsToLink = [ "/share/bash-completion" ];

  nixpkgs.config.permittedInsecurePackages = [
    "ventoy-1.1.18"
  ];

  environment.systemPackages = [
    pkgs.audacious
    pkgs.bat
    pkgs.brightnessctl
    pkgs.dos2unix
    pkgs.fastfetch
    pkgs.file
    pkgs.ghostty
    pkgs.hwloc
    pkgs.inotify-tools
    pkgs.iotop
    pkgs.jq
    pkgs.jqp
    pkgs.killall
    pkgs.kitty
    pkgs.libclang
    pkgs.libgcc
    pkgs.libnotify
    pkgs.librewolf
    pkgs.lsof
    pkgs.ntfs3g
    pkgs.onefetch
    pkgs.parted
    pkgs.playerctl
    pkgs.pulseaudio
    pkgs.ranger
    pkgs.smartmontools
    pkgs.stow
    pkgs.tree
    pkgs.udisks
    pkgs.unzip
    pkgs.usbutils
    pkgs.util-linux
    pkgs.ventoy-full
    pkgs.wget
    pkgs.android-tools
    pkgs.krita

    pkgs.android-file-transfer
  ];

  services.gvfs.enable = true;

  # set power profile to performance if ac plugged
  # or set power profile to powersave if on battery
  # this only checks at boot time, its not smart enough
  # to detect plugging/unplugging at system runtime
  systemd.services.boot-power-profile = {
    description = "Set power profile based on AC state at boot";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    path = [ pkgs.kmod ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
    };
    script = ''
      if cat /sys/class/power_supply/AC0/online | grep -q "1"; then
        echo performance | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
      else
        ${pkgs.powertop}/bin/powertop --auto-tune
      fi
    '';
  };

  programs = {
    dconf.enable = true;
  };

  modules.syncthing.role = "client";
 
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?
 }
