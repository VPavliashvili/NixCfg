{
  lib,
  config,
  pkgs,
  mainUser,
  inputs,
  ...
}:
with lib; let
  cfg = config.modules.work;
  bank = import "${inputs.private}/bank/bank.nix";
in {
  options.modules.work = {
    vpn = {
      enable = mkEnableOption "enable work vpn";
    };
  };

  config = mkIf cfg.vpn.enable {
    # openconnect reads the pfx directly (-c), no extraction or system trust needed
    age.secrets.liberty-cert-pwd = {
      file = ../../../../secrets/liberty-cert-pwd.age;
      owner = mainUser;
      mode = "0400";
    };
    age.secrets.liberty-cert-pfx = {
      file = ../../../../secrets/liberty-cert-pfx.age;
      owner = mainUser;
      mode = "0400";
    };

    security.polkit.enable = true;

    environment.systemPackages = [
      pkgs.openssl
      pkgs.openconnect
      pkgs.vpnc-scripts
      (pkgs.writeShellScriptBin "connectwork" ''
        # password rotates every 3 months, asked at runtime instead of being stored
        read -rsp "bank password for ${bank.user}: " pwd
        echo
        cert_pwd=$(cat ${config.age.secrets.liberty-cert-pwd.path})
        pfx_path="${config.age.secrets.liberty-cert-pfx.path}"

        # extracting --servercert
        pin=$(echo "no" | openconnect \
          -s vpnc-script \
          -c $pfx_path \
          ${bank.vpnUrl} \
          --user=${bank.user} \
          --passwd-on-stdin \
          --key-password=$cert_pwd 2>&1 | grep -oP 'pin-sha256:\S+')

        echo "$pwd" | openconnect \
          -s vpnc-script \
          -c $pfx_path \
          ${bank.vpnUrl} \
          --user=${bank.user} \
          --passwd-on-stdin \
          --servercert $pin \
          --key-password=$cert_pwd
      '')
    ];
  };
}
