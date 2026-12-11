{
  config,
  pkgs,
  mainUser,
  allowedHosts,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ./features.nix
    ./work.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "doriath";
  networking.networkmanager.enable = true;

  # Keep commented while installing over the phone; enable when doriath moves to the old PC's cable.
  # networking.proxy.default = "http://192.168.137.1:8080";
  # networking.proxy.noProxy = "127.0.0.1,localhost,192.168.137.0/24,192.168.1.0/24,10.0.0.0/24";

  time.timeZone = "Asia/Tbilisi";
  i18n.defaultLocale = "en_US.UTF-8";

  services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
  };
  networking.firewall.allowedTCPPorts = [22];

  users.users.${mainUser}.openssh.authorizedKeys.keys = allowedHosts;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.pathsToLink = ["/share/bash-completion"];

  environment.systemPackages = [
    pkgs.bat
    pkgs.dos2unix
    pkgs.fastfetch
    pkgs.file
    pkgs.ghostty
    pkgs.inotify-tools
    pkgs.iotop
    pkgs.jq
    pkgs.killall
    pkgs.kitty
    pkgs.librewolf
    pkgs.lsof
    pkgs.ntfs3g
    pkgs.parted
    pkgs.pciutils
    pkgs.smartmontools
    pkgs.stow
    pkgs.tree
    pkgs.unzip
    pkgs.usbutils
    pkgs.util-linux
    pkgs.wget
  ];

  programs.dconf.enable = true;

  system.stateVersion = "26.11"; # first install of this machine: 2026-12-11
}
