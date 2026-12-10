{
  config,
  pkgs,
  mainUser,
  allowedHosts,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ../common/modules/networking/testing.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "moria"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # my custom option
  modules.networking.testingTools = true;

  # Set your time zone.
  time.timeZone = "Asia/Tbilisi";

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

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  environment.systemPackages = with pkgs; [
    speedtest-cli
    btop
    zellij
    tree
    fzf
    powertop
    fastfetch
    tmux

    smartmontools
    lsiutil
    sg3_utils
  ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
  };

  programs.coolercontrol = {
    enable = true;
  };
  boot.kernelModules = ["nct6775" "coretemp"]; # this for coolercontrol
  systemd.services.coolercontrold.environment = {
    CC_HOST_IP4 = "0.0.0.0";
    CC_HOST_IP6 = "::";
  };

  programs.git = {
    enable = true;
  };

  services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
  };

  networking.firewall.allowedTCPPorts = [
    22
    11987 # coolercontrol port
    2049 # nfs port
  ];

  users.users.${mainUser} = {
    openssh.authorizedKeys.keys = allowedHosts;
  };

  # zfs stuff start

  # head -c 8 /etc/machine-id
  networking.hostId = "d2d86180";

  boot.supportedFilesystems = ["zfs"];
  boot.zfs.forceImportRoot = false;
  boot.zfs.extraPools = ["nas"];

  services.zfs.autoSnapshot.enable = false;

  services.sanoid = {
    enable = true;
    templates = {
      media = {
        hourly = 0;
        daily = 7;
        monthly = 3;
        yearly = 0;
        autosnap = true;
        autoprune = true;
      };
      photos = {
        hourly = 0;
        daily = 30;
        monthly = 12;
        yearly = 0;
        autosnap = true;
        autoprune = true;
      };
      music = {
        hourly = 0;
        daily = 14;
        monthly = 3;
        yearly = 0;
        autosnap = true;
        autoprune = true;
      };
      knowledge = {
        hourly = 24;
        daily = 30;
        monthly = 12;
        yearly = 3;
        autosnap = true;
        autoprune = true;
      };
    };
    datasets = {
      "nas/shares" = {
        useTemplate = ["media"];
        recursive = true;
      };
      "nas/immich" = {useTemplate = ["photos"];};
      "nas/music" = {useTemplate = ["music"];};
      "nas/knowledge" = {useTemplate = ["knowledge"];};
    };
  };
  # zfs stuff end

  # pin 'media' group gid to 992 same as rivendell
  users.groups.media.gid = 992;

  # pin 'music' group gid to 2300 same as rivendell
  users.groups.music.gid = 2300;

  # pin 'immich' group gid to 2283 same as rivendell
  users.groups.immich.gid = 2283;
  users.users.immich = {
    uid = 2283;
    group = "immich";
    isSystemUser = true;
  };

  # owner of nas/knowledge; syncthing itself runs on rivendell,
  # nixos pins the syncthing uid/gid (237) the same on every host
  users.groups.syncthing.gid = config.ids.gids.syncthing;
  users.users.syncthing = {
    uid = config.ids.uids.syncthing;
    group = "syncthing";
    isSystemUser = true;
  };

  # file sharing and zfs structure related
  # done declaratively instead of manually doing multiple mkdir -p
  # also this will run on every activation and boot but won't touch existing files inside
  systemd.tmpfiles.rules = [
    # d means create directory if missing and enforce mode/owner/group on it
    # and - means nevel clean up
    # order is:  d path mode user group age
    "d /nas/shares/media                          2775 root media -"
    "d /nas/shares/media/downloads                2775 root media -"
    "d /nas/shares/media/downloads/complete       2775 root media -"
    "d /nas/shares/media/downloads/complete/movies   2775 root media -"
    "d /nas/shares/media/downloads/complete/prowlarr 2775 root media -"
    "d /nas/shares/media/downloads/complete/tv       2775 root media -"
    "d /nas/shares/media/downloads/incomplete        2775 root media -"
    "d /nas/shares/media/downloads/incomplete/prowlarr  2775 root media -"
    "d /nas/shares/media/downloads/incomplete/radarr    2775 root media -"
    "d /nas/shares/media/downloads/incomplete/tv-sonarr 2775 root media -"
    "d /nas/shares/media/media                    2775 root media -"
    "d /nas/shares/media/media/books              2775 root media -"
    "d /nas/shares/media/media/Movies             2775 root media -"
    "d /nas/shares/media/media/Tv_Shows           2775 root media -"

    "d /nas/immich 0750 immich immich -"

    "d /nas/music                          2775 root music -"
    "d /nas/music/library                  2775 root music -"
    "d /nas/music/downloads                2775 root music -"
    "d /nas/music/downloads/complete       2775 root music -"
    "d /nas/music/downloads/incomplete     2775 root music -"

    "d /nas/knowledge 0700 syncthing syncthing -"
  ];

  # share media subdir for rivendell and its arr stack
  services.nfs.server = {
    enable = true;
    # given ip is statically assigned to rivendell
    # on the router(opnsense) level but eventually gotta refactor
    # this(and such cases) out into internal dns names
    exports = ''
      /nas/shares/media 192.168.1.240(rw,sync,no_subtree_check)
      /nas/immich       192.168.1.240(rw,sync,no_subtree_check)
      /nas/music        192.168.1.240(rw,sync,no_subtree_check)
      /nas/knowledge    192.168.1.240(rw,sync,no_subtree_check)
    '';
  };

  # nixos defaults to this epxression(with randomized hour)
  # but having it pinned gives extra reliability
  # just in case if nixos future updates break this time which
  # might cause scrub and smartd selftest to overlap with each other
  services.zfs.autoScrub = {
    enable = true;
    interval = "*-*-01 02:00:00";
    randomizedDelaySec = "0";

    pools = ["nas"]; # omit for all pools(rn only having nas)
  };

  systemd.services.disk-scterc = {
    description = "Set SCT ERC on SATA pool drives";
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    # at this moment there are only two sata
    # drives inside moria if i add another sata in the
    # zfs pool in future the list below  should be expand
    script = ''
      for d in /dev/disk/by-id/ata-TOSHIBA_MG03ACA400_Y4BHK4L5F \
               /dev/disk/by-id/ata-TOSHIBA_MG03ACA400_Y4BHK4L6F; do
        ${pkgs.smartmontools}/bin/smartctl -l scterc,70,70 "$d"
      done
    '';
  };

  services.smartd = let
    dailyShort = "S/../.././01"; # perform short self test every day at 01AM
    monthlyLong = "L/../15/./02"; # perform long self test every 15th of each month at 02AM
    tempWarn = "4,50,55"; # log when 4°C change happens after previous check, info at 50°C, critical at 55°C
  in {
    enable = true;
    defaults.autodetected = "-a -s (${dailyShort}|${monthlyLong}) -W ${tempWarn}";

    notifications = {
      test = false;
      mail = {
        enable = true;
        sender = "moria@esgalmar.net";
        recipient = "admin@esgalmar.net";
      };
    };
  };

  age.secrets.moria-smtp.file = ../../secrets/moria-smtp.age;

  programs.msmtp = {
    enable = true;
    setSendmail = true; # provides /run/wrappers/bin/sendmail for smartd
    defaults = {
      aliases = "/etc/aliases";
      port = 587;
      tls = "on";
      tls_starttls = "on";
      tls_trust_file = "/etc/ssl/certs/ca-certificates.crt";
      auth = "plain";
      syslog = "on";
    };
    accounts.default = {
      host = "mail-eu.smtp2go.com";
      user = "esgalmar-moria";
      from = "moria@esgalmar.net";
      passwordeval = "${pkgs.coreutils}/bin/cat ${config.age.secrets.moria-smtp.path}";
    };
  };

  environment.etc.aliases.text = ''
    root: admin@esgalmar.net
    default: admin@esgalmar.net
  '';

  services.zfs.zed = {
    enableMail = false;
    settings = {
      ZED_EMAIL_ADDR = ["root"];
      ZED_EMAIL_PROG = "${pkgs.msmtp}/bin/msmtp";
      ZED_EMAIL_OPTS = "@ADDRESS@";
      ZED_NOTIFY_INTERVAL_SECS = 3600;
      ZED_NOTIFY_VERBOSE = true;
      ZED_SCRUB_AFTER_RESILVER = true;
    };
  };

  system.stateVersion = "25.05";
}
