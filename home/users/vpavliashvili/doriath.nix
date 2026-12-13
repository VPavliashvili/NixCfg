{
  lib,
  config,
  pkgs,
  unstable,
  inputs,
  ...
}: let
  bank = import "${inputs.private}/bank/bank.nix";
in {
  imports = [
    ../../features/cli
    ../../features/gui
    ../../features/misc
    ../../features/wms/wayland
    ./home.nix
  ];

  features = {
    cli = {
      oh-my-posh.enable = true;
      bash = {
        enable = true;
        fzf.enable = true;
      };
      zellij.enable = true;
      git = {
        name = "Vakhtang Pavliashvili";
        email = bank.email;
        useSshSign = false;
      };
    };
    misc = {
      fonts.enable = true;
    };
  };

  # tfs: windows auth (negotiate/ntlm via bank-login), no stored password
  programs.git.settings.http.${bank.tfsUrl}.emptyAuth = true;

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  gtk = {
    enable = true;

    gtk4.theme = config.gtk.theme;

    theme = {
      package = pkgs.flat-remix-gtk;
      name = "Flat-Remix-GTK-Blue-Dark";
    };

    iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };

    font = {
      name = "Sans";
      size = 11;
    };
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = ["qemu:///system"];
      uris = ["qemu:///system"];
    };
  };
}
