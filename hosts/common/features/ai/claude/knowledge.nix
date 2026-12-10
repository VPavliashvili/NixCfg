{
  config,
  lib,
  mainUser,
  ...
}: let
  cfg = config.features.ai.claude;
  user = config.users.users.${mainUser};
  claudeDir = "${user.home}/.claude";
  shared = "${user.home}/knowledge/claude";
  linked = ["projects" "plans"];
in {
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (config.modules.syncthing.role or null) == "client";
        message = "features.ai.claude: needs modules.syncthing.role = \"client\", otherwise ~/knowledge is never synced";
      }
    ];

    # L, not L+: never replaces an existing path, so a host's own dirs have to be moved aside first (cutover)
    systemd.tmpfiles.rules =
      ["d ${claudeDir} 0700 ${mainUser} ${user.group} -"]
      ++ map (d: "L ${claudeDir}/${d} - - - - ${shared}/${d}") linked
      ++ [
        # a stub, not a symlink: claude may rewrite the file via rename, which would replace a symlink
        "f ${claudeDir}/CLAUDE.md 0644 ${mainUser} ${user.group} - @~/knowledge/claude/CLAUDE.md"
      ];
  };
}
