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

  features.cli.neovim.enable = true;
}
