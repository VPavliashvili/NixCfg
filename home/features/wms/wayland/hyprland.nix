{
  pkgs,
  config,
  osConfig,
  lib,
  ...
}:
with lib; let
  gpuDevices = config.features.wms.wayland.gpuDevices;
in {
  config = mkIf (osConfig.features.wms.wayland.hyprland.enable) {
    home.file.".config/hypr" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/hyprland/.config/hypr";
      recursive = true;
    };

    # pick whether to use hy3 plugin layout or builtin dwindle
    home.file.".config/hypr-nix-additions.lua".text =
      if osConfig.features.wms.wayland.hyprland.hy3.enable
      then ''
        hl.plugin.load("${pkgs.hyprlandPlugins.hy3}/lib/libhy3.so")
        require("hy3")
      ''
      else ''
        require("dwindle")
      '';

    features.wms.wayland.launchParams.hyprland =
      optionals (gpuDevices != null) [
        "export AQ_DRM_DEVICES=${gpuDevices}"
      ]
      ++ [
        # to be able to share ~/bin/ or ~/scripts dir to run sessions script
        "export PATH=\"$HOME/bin:$PATH\""
        "export PATH=\"$HOME/scripts:$PATH\""

        "exec start-hyprland"
      ];
  };
}
