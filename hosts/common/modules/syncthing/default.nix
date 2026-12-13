{
  lib,
  config,
  mainUser,
  ...
}: let
  cfg = config.modules.syncthing;
  home = config.users.users.${mainUser}.home;
  hubLocation = "/mnt/nas/knowledge";

  hub = {
    name = "rivendell";
    id = "H2AFTDV-7SLEE36-NWQT57W-QWMFOMB-RSKV57C-PFL3ACB-M63LYEN-LUL7LQU";
    address = "tcp://192.168.1.240:22000";
  };
  clients = {
    dorthonion = "M3WIRUC-QSTQ4OK-UKQDST7-Z26GSIN-NNUMEK2-FF4KMCP-3N2QZWL-DDCJQAI";
    parthGalen = "MZTPKU7-UYUFHWL-C52Y5X2-2D6QNAT-NPNYUN6-FWB22PL-6MEIXI2-NFM4SQN";
    doriath = "3Z3KT3J-HPNI66W-X2NFVYK-N52U64U-2UJZXBD-MQCROXV-VKRNT2S-6HBSOQO";
  };

  commonOptions = {
    globalAnnounceEnabled = false;
    localAnnounceEnabled = false;
    relaysEnabled = false;
    natEnabled = false;
    urAccepted = -1; # no usage reporting
  };
in {
  options.modules.syncthing = with lib; {
    role = mkOption {
      type = types.nullOr (types.enum ["hub" "client"]);
      default = null;
      description = "syncthing role in the knowledge sync setup, null disables it";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.role != null) {
      services.syncthing = {
        enable = true;
        openDefaultPorts = false; # would also open 21027 (discovery), not wanted
        guiAddress = "127.0.0.1:8384";
        settings.options = commonOptions;
      };
    })

    (lib.mkIf (cfg.role == "hub") {
      fileSystems.${hubLocation} = {
        device = "192.168.1.241:/nas/knowledge";
        fsType = "nfs";
        options = [
          "nfsvers=4.2"
          "x-systemd.automount"
          "noauto"
          "_netdev"
          "x-systemd.mount-timeout=10s"
        ];
      };

      # default user/group 'syncthing' is pinned by nixos to uid/gid 237,
      # same as the owner of /nas/knowledge on moria
      services.syncthing.settings = {
        # clients always dial in, so no addresses needed (defaults to dynamic)
        devices = lib.mapAttrs (_: id: {inherit id;}) clients;
        folders.knowledge = {
          path = hubLocation;
          devices = lib.attrNames clients;
          versioning = {
            type = "trashcan";
            params.cleanoutDays = "30";
          };
        };
      };

      # never start syncing into an empty local dir when moria isn't mounted
      systemd.services.syncthing.unitConfig.RequiresMountsFor = [hubLocation];

      networking.firewall.allowedTCPPorts = [22000];
      networking.firewall.allowedUDPPorts = [22000];
    })

    (lib.mkIf (cfg.role == "client") {
      services.syncthing = {
        user = mainUser;
        group = "users";
        dataDir = home;
        settings = {
          devices.${hub.name} = {
            inherit (hub) id;
            addresses = [hub.address];
          };
          folders.knowledge = {
            path = "${home}/knowledge";
            devices = [hub.name];
          };
        };
      };
    })
  ];
}
