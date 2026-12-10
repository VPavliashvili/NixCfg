{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.ai.claude;

  launcher = pkgs.writeShellApplication {
    name = "claude";
    runtimeInputs = [pkgs.git pkgs.coreutils pkgs.findutils];
    text = ''
      # one projects/<name>/ per repo on every host: basename of the main worktree,
      # so linked worktrees and subdirs share it; outside a repo: global
      name=global
      if common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
        if [ "$(basename "$common")" = .git ]; then
          repo="$(dirname "$common")"
        else
          repo="$common" # bare repo
        fi
        case "$repo" in
          "$HOME" | / | /home | /nix | /nix/* | /etc | /etc/*) ;;
          *) name="$(basename "$repo" .git)" ;;
        esac
      fi
      # claude ignores names outside [A-Za-z0-9_-]{1,64} and silently falls back to the path-derived one
      name="''${name//[^A-Za-z0-9_-]/_}"
      name="''${name:0:64}"

      conflicts="$(find "$HOME/knowledge" -name '*.sync-conflict-*' 2>/dev/null | wc -l)"
      if [ "$conflicts" -gt 0 ]; then
        echo "claude: $conflicts syncthing conflict file(s) under ~/knowledge, ask claude to merge them" >&2
      fi

      export CLAUDE_CONFIG_DIR="$HOME/.claude"
      export CLAUDE_CODE_PROJECT_DIR_NAME="$name"
      exec ${lib.getExe cfg.backend} "$@"
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [launcher];
  };
}
