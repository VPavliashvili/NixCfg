{...}: {
  imports = [
    ../common/features
  ];

  features.wms = {
    wayland.hyprland = {
      enable = true;
      useWallpapers = false;
    };
  };

  features.wms.notifications.useDunst = true;

  features.dev.database.dbms.dbeaver.enable = true;

  features.cli.neovim.enable = true;

  features.ai.claude = {
    enable = true;
    jailed = false;
  };
}
