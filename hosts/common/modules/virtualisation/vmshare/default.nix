# SMB share from host to Windows guests on the libvirt NAT network.
# Guest-only share: no Samba user and no password. Reachable only from cfg.subnet (virbr0) and localhost.
{
  lib,
  config,
  mainUser,
  ...
}: let
  cfg = config.virtualisation.vmshare;
  home = config.users.users.${mainUser}.home;
in {
  options.virtualisation.vmshare = with lib; {
    enable = mkEnableOption "enable SMB share for windows virtual machines from the host side";
    path = mkOption {
      type = types.str;
      default = "${home}/virtShare";
    };
    network = mkOption {
      type = types.enum ["nat" "bridge"];
      default = "nat";
    };
    bridge = mkOption {
      type = types.str;
      default = "virbr0";
    };
    subnet = mkOption {
      type = types.str;
      default = "192.168.122.";
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        # this is like assert.true from xunit
        assertion = cfg.network == "nat";
        message = "virtualisation.vmshare: network = \"${cfg.network}\" is not supported (only \"nat\")";
      }
    ];

    services.samba = {
      enable = true;
      nmbd.enable = false;
      winbindd.enable = false;

      settings = {
        global = {
          "server min protocol" = "SMB3";
          "hosts allow" = "${cfg.subnet} 127.0.0.1";
          "hosts deny" = "0.0.0.0/0";
          "map to guest" = "Bad User";
          "load printers" = "no";
          "disable spoolss" = "yes";
        };

        vmshare = {
          path = cfg.path;
          "read only" = "no";
          "force user" = mainUser;
          "force group" = "users";
          "create mask" = "0644";
          "directory mask" = "0755";
          "acl allow execute always" = "yes";
          "guest ok" = "yes";
          "guest only" = "yes";
        };
      };
    };
    networking.firewall.interfaces.${cfg.bridge}.allowedTCPPorts = [445];
    systemd.tmpfiles.rules = ["d ${cfg.path} 0755 ${mainUser} users -"];
  };
}
