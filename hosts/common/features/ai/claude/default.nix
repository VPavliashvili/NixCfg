{
  lib,
  config,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.ai.claude;

  claudePkgs = import inputs.nixpkgs {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfreePredicate = p: lib.getName p == "claude-code";
  };
in {
  imports = [
    ./launcher.nix
    ./jail.nix
    ./knowledge.nix
  ];

  options.features.ai.claude = with lib; {
    enable = mkEnableOption "Claude Code CLI";
    jailed = mkOption {
      type = types.bool;
      default = true;
      description = "run Claude Code confined in a bubblewrap jail";
    };
    backend = mkOption {
      type = types.package;
      internal = true;
      description = "program the launcher hands over to (the bwrap jail when jailed)";
    };
  };

  # unjailed, the launcher execs claude-code directly,
  # with the same knowledge links and per-repo project names as the jailed hosts
  config = lib.mkIf (cfg.enable && !cfg.jailed) {
    features.ai.claude.backend = claudePkgs.claude-code;
  };
}
