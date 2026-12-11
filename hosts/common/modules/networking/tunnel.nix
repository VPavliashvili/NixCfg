{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.modules.networking.tunnel;
in {
  options.modules.networking.tunnel = {
    role = mkOption {
      type = types.nullOr (types.enum ["server" "client"]);
      default = null;
      description = "wstunnel role of this host";
    };
    domain = mkOption {
      type = types.str;
      default = "tunnel.esgalmar.net";
    };
    port = mkOption {
      type = types.port;
      default = 8580;
      description = "local port of the wstunnel server, behind caddy";
    };
    wireguardEndpoint = mkOption {
      type = types.str;
      default = "192.168.1.1";
      description = "the only destination the server forwards to (OPNsense WireGuard), port 51820";
    };
    localPort = mkOption {
      type = types.port;
      default = 51820;
      description = "client: local udp port that wireguard uses as its endpoint (127.0.0.1)";
    };
    httpProxy = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "192.168.137.1:8080";
      description = "client: http proxy (host:port) to reach the server through, null = direct";
    };
  };

  config = mkMerge [
    (mkIf (cfg.role == "server") {
      assertions = [
        {
          assertion = config.modules.networking.enableCaddy;
          message = "modules.networking.tunnel server needs modules.networking.enableCaddy";
        }
      ];

      # WSTUNNEL_RESTRICT_HTTP_UPGRADE_PATH_PREFIX: the path prefix acts as the shared secret
      age.secrets.wstunnel-env.file = ../../../../secrets/wstunnel-env.age;

      services.wstunnel = {
        enable = true;
        servers.wireguard = {
          listen = {
            host = "127.0.0.1";
            port = cfg.port;
            enableHTTPS = false; # caddy terminates tls
          };
          environmentFile = config.age.secrets.wstunnel-env.path;
          settings.restrict-to = [
            {
              host = cfg.wireguardEndpoint;
              port = 51820;
            }
          ];
        };
      };

      services.caddy.virtualHosts.${cfg.domain}.extraConfig = ''
        tls {
          dns cloudflare {env.CLOUDFLARE_API_TOKEN}
        }
        reverse_proxy localhost:${toString cfg.port}
      '';
    })

    (mkIf (cfg.role == "client") {
      # WSTUNNEL_HTTP_UPGRADE_PATH_PREFIX: must match the server's restrict prefix
      age.secrets.wstunnel-env.file = ../../../../secrets/wstunnel-env.age;

      services.wstunnel = {
        enable = true;
        clients.wireguard = {
          connectTo = "wss://${cfg.domain}:443";
          environmentFile = config.age.secrets.wstunnel-env.path;
          settings =
            {
              local-to-remote = ["udp://127.0.0.1:${toString cfg.localPort}:${cfg.wireguardEndpoint}:51820?timeout_sec=0"];
            }
            // optionalAttrs (cfg.httpProxy != null) {
              http-proxy = cfg.httpProxy;
            };
        };
      };

      # the module only restarts on failure; keep the tunnel up no matter how it exits
      systemd.services.wstunnel-client-wireguard.serviceConfig = {
        Restart = mkForce "always";
        RestartMaxDelaySec = mkForce "30s";
      };
    })
  ];
}
