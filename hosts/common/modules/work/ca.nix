{
  lib,
  config,
  inputs,
  ...
}:
with lib; let
  cfg = config.modules.work;
in {
  options.modules.work.trustBankCA = mkOption {
    type = types.bool;
    default = false;
    description = "trust the bank's internal root + intermediate CA in the system bundle";
  };

  config = mkIf cfg.trustBankCA {
    # public CA certs from the private repo (root valid to 2032, intermediate to 2031)
    security.pki.certificateFiles = [
      "${inputs.private}/pub-certs/lb-root-ca.pem"
      "${inputs.private}/pub-certs/lb-intermediate-ca.pem"
    ];
  };
}
