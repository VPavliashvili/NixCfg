{
  config,
  inputs,
  lib,
  pkgs,
  mainUser,
  allowedHosts,
  ...
}: let
  bank = import "${inputs.private}/bank/bank.nix";
in {
  imports = [
    ./hardware-configuration.nix
    ./virtualisation.nix
    ./features.nix
    ./work.nix
    ../common/modules/networking
    ../common/modules/syncthing
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "doriath";
  networking.networkmanager.enable = true;
  networking.networkmanager.ensureProfiles.profiles.office = {
    connection = {
      id = "office";
      uuid = "5d1c0f7e-2b8a-4c3e-9f61-0a7d3b2e8c41";
      type = "ethernet";
      interface-name = "enp1s0";
      autoconnect = true;
      autoconnect-priority = 10;
    };
    ipv4 = {
      method = "manual";
      address1 = "192.168.137.50/24";
      route1 = "10.0.0.0/8,192.168.137.1";
      route2 = "172.16.0.0/12,192.168.137.1";
      route3 = "192.168.0.0/16,192.168.137.1";
      dns = "${bank.dns};";
      dns-search = "${bank.searchDomain};"; # this make short bank names work, like on windows

      never-default = true;
    };
    ipv6.method = "ignore";
  };

  services.resolved.enable = true;
  # NM marks enp1s0 as a DNS default route; global ~. keeps every non-bank lookup on the global servers (tunnel)
  services.resolved.domains = ["~."];
  networking.nameservers = ["1.1.1.1" "1.0.0.1"]; # reached through the tunnel

  networking.timeServers = [bank.ntp];

  security.krb5 = {
    enable = true;
    settings.libdefaults = {
      default_realm = bank.realm;
      dns_lookup_kdc = true;
      rdns = false;
    };
  };
  # krb5 only for kinit/tickets; don't let it into PAM (sshd/login/sudo password checks)
  security.pam.krb5.enable = false;

  modules.syncthing.role = "client";

  modules.networking.tunnel.role = "client";
  modules.networking.tunnel.httpProxy = "192.168.137.1:8080";

  age.secrets.wg-private.file = ../../secrets/wg-doriath-private.age;

  networking.wg-quick.interfaces.wg0 = {
    address = ["10.0.0.5/24"]; # peer defined in opnsense wireguard peers
    privateKeyFile = config.age.secrets.wg-private.path;
    autostart = true;
    mtu = 1280; # wireguard inside tcp/tls: leave room for the extra headers
    table = "main"; # plain default route via wg0, no fwmark policy routing
    peers = [
      {
        publicKey = "QQ3LpJXa3C0FhAIit1BH0vtfRs4QKJVzNQ+cQ9oCOHk=";
        allowedIPs = ["0.0.0.0/0" "192.168.1.0/24"];
        endpoint = "127.0.0.1:${toString config.modules.networking.tunnel.localPort}"; # local wstunnel client
        persistentKeepalive = 25;
      }
    ];
  };
  networking.hosts."192.168.122.253" = ["devmachine"];

  time.timeZone = "Asia/Tbilisi";
  i18n.defaultLocale = "en_US.UTF-8";

  services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
    KbdInteractiveAuthentication = false; # PAM unix auth is on below: keep kbd-interactive closed everywhere
  };
  # emergency ssh path from old pc to doriath
  services.openssh.extraConfig = ''
    Match Address 192.168.137.1
      PasswordAuthentication yes
  '';
  security.pam.services.sshd.unixAuth = lib.mkForce true; # sshd module sets it from the global PasswordAuthentication
  networking.firewall.allowedTCPPorts = [22];

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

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
    pkgs.waypipe
    pkgs.wget
  ];

  programs.dconf.enable = true;

  system.stateVersion = "26.11"; # first install of this machine: 2026-12-11
}
