{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
with lib; let
  cfg = config.modules.work.ntlm;
  # bank details live in the private flake input
  inherit (import "${inputs.private}/bank/bank.nix") user domain realm;
in {
  options.modules.work.ntlm = {
    enable = mkEnableOption "windows auth (Integrated Security) via gss-ntlmssp + bank-login";
  };

  config = mkIf cfg.enable {
    # nixpkgs krb5 ignores /etc/gss/mech.d (reads its own store path), so point it here explicitly
    environment.etc."gss/mech".text = ''
      gssntlmssp_v1 1.3.6.1.4.1.311.2.2.10 ${pkgs.gss-ntlmssp}/lib/gssntlmssp/gssntlmssp.so
    '';

    # shells only (set-environment): bank creds live in the tmpfs runtime dir, gone on logout/reboot
    environment.variables = {
      GSS_MECH_CONFIG = "/etc/gss/mech";
      NTLMUSER = user; # default would be $USER (vpavliashvili), not the bank account
      NTLM_USER_FILE = "$XDG_RUNTIME_DIR/bank-ntlm";
    };

    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "bank-login";
        runtimeInputs = [pkgs.krb5];
        text = ''
          f="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR not set}/bank-ntlm"
          read -rsp "bank password for ${domain}\\${user}: " pw
          echo
          case "$pw" in
            *:*) echo "password contains ':' which gss-ntlmssp's file format can't hold" >&2; exit 1 ;;
          esac
          # kinit doubles as the password check (the domain controller decides)
          if ! printf '%s\n' "$pw" | kinit "${user}@${realm}" >/dev/null; then
            echo "kinit failed: wrong password or no route to the domain controller" >&2
            exit 1
          fi
          (umask 077; printf '%s:%s:%s\n' "${domain}" "${user}" "$pw" > "$f")
          unset pw
          echo "ok: kerberos ticket + NTLM credentials in $f (until logout/reboot)"
        '';
      })
      (pkgs.writeShellApplication {
        name = "bank-logout";
        runtimeInputs = [pkgs.krb5];
        text = ''
          rm -f "''${XDG_RUNTIME_DIR:?}/bank-ntlm"
          kdestroy -q || true
          echo "bank credentials removed"
        '';
      })
    ];
  };
}
