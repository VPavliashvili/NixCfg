{
  lib,
  config,
  ...
}: let
  cfg = config.features.ai.claude;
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

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.jailed;
        message = "features.ai.claude: jailed = false is not implemented yet";
      }
    ];
  };
}
