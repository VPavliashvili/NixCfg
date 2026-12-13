let
  keys = import ../keys.nix;

  hostkeys = builtins.attrValues keys.hosts;
  workFromHomeHosts = [keys.hosts.dorthonion keys.hosts.parthgalen keys.hosts.numenor];
in {
  "liberty-cert-pwd.age".publicKeys = workFromHomeHosts;
  "liberty-cert-pfx.age".publicKeys = workFromHomeHosts;

  "duckdns-token.age".publicKeys = hostkeys;
  "cloudflare-token.age".publicKeys = hostkeys;

  "wg-dorthonion-private.age".publicKeys = [keys.hosts.dorthonion];
  "wg-parthgalen-private.age".publicKeys = [keys.hosts.parthgalen];
  "wg-numenor-private.age".publicKeys = [keys.hosts.numenor];
  "wg-doriath-private.age".publicKeys = [keys.hosts.doriath];

  "wstunnel-env.age".publicKeys = [keys.hosts.rivendell keys.hosts.doriath];

  "lldap-jwt.age".publicKeys = [keys.hosts.rivendell];
  "lldap-admin-pass.age".publicKeys = [keys.hosts.rivendell];

  "authelia-jwt.age".publicKeys = [keys.hosts.rivendell];
  "authelia-session.age".publicKeys = [keys.hosts.rivendell];
  "authelia-storage.age".publicKeys = [keys.hosts.rivendell];
  "authelia-smtp.age".publicKeys = [keys.hosts.rivendell];
  "authelia-oidc-hmac.age".publicKeys = [keys.hosts.rivendell];
  "authelia-oidc-jwk.age".publicKeys = [keys.hosts.rivendell];
  "authelia-oidc-immich.age".publicKeys = [keys.hosts.rivendell];

  "moria-smtp.age".publicKeys = [keys.hosts.moria];

  "navidrome-env.age".publicKeys = [keys.hosts.rivendell];

  "slskd-env.age".publicKeys = [keys.hosts.rivendell];
}
