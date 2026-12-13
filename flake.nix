{
  description = ''
    For questions just DM me on X: https://twitter.com/@m3tam3re
    There is also some NIXOS content on my YT channel: https://www.youtube.com/@m3tam3re

    One of the best ways to learn NIXOS is to read other peoples configurations. I have personally learned a lot from Gabriel Fontes configs:
    https://github.com/Misterio77/nix-starter-configs
    https://github.com/Misterio77/nix-config

    Please also check out the starter configs mentioned above.
  '';

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    agenix.url = "github:ryantm/agenix";
    private = {
      url = "git+ssh://git@codeberg.org/vpavliashvili/flakesecrets";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zjstatus.url = "github:dj95/zjstatus";
    zellij-switch.url = "github:mostafaqanbaryan/zellij-switch";
    i915-sriov-dkms = {
      url = "github:strongtz/i915-sriov-dkms";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    midscroll = {
      url = "github:VPavliashvili/midscroll-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    home-manager,
    nixpkgs,
    ...
  } @ inputs: let
    inherit (self) outputs;
    unstable = inputs.unstable.legacyPackages."x86_64-linux";

    sshKeys = import ./keys.nix;
  in {
    packages.x86_64-linux = import ./pkgs nixpkgs.legacyPackages.x86_64-linux;
    overlays = import ./overlays {inherit inputs;};
    nixosConfigurations = {
      parthGalen = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = [sshKeys.users.stranger.dorthonion sshKeys.users.stranger.numenor];
          mainUser = "stranger";
        };
        modules = [
          ./hosts/parthGalen
          inputs.agenix.nixosModules.default
          inputs.i915-sriov-dkms.nixosModules.default
          inputs.midscroll.nixosModules.default

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.stranger = import ./home/users/stranger/parthGalen.nix;
            home-manager.extraSpecialArgs = {
              inherit inputs;
              outputs = outputs;
              sshpub = sshKeys.users.stranger.parthGalen;
            };
          }
        ];
      };
      dorthonion = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = [sshKeys.users.stranger.parthGalen];
          mainUser = "stranger";
        };
        modules = [
          ./hosts/dorthonion
          inputs.agenix.nixosModules.default
          inputs.i915-sriov-dkms.nixosModules.default
          inputs.midscroll.nixosModules.default

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.stranger = import ./home/users/stranger/dorthonion.nix;
            home-manager.extraSpecialArgs = {
              inherit inputs;
              outputs = outputs;
              sshpub = sshKeys.users.stranger.dorthonion;
            };
          }
        ];
      };
      numenor = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = [sshKeys.users.stranger.parthGalen sshKeys.users.stranger.dorthonion];
          mainUser = "stranger";
        };
        modules = [
          ./hosts/numenor
          inputs.agenix.nixosModules.default
          inputs.i915-sriov-dkms.nixosModules.default
          inputs.midscroll.nixosModules.default

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.stranger = import ./home/users/stranger/numenor.nix;
            home-manager.extraSpecialArgs = {
              inherit inputs;
              outputs = outputs;
              sshpub = sshKeys.users.stranger.numenor;
            };
          }
        ];
      };
      rivendell = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = builtins.attrValues sshKeys.users.stranger;
          mainUser = "stranger";
        };
        modules = [
          ./hosts/rivendell
          inputs.agenix.nixosModules.default
        ];
      };
      moria = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = builtins.attrValues sshKeys.users.stranger;
          mainUser = "stranger";
        };
        modules = [
          ./hosts/moria
          inputs.agenix.nixosModules.default
        ];
      };
      doriath = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs unstable;
          allowedHosts = [sshKeys.users.stranger.parthGalen sshKeys.users.stranger.dorthonion sshKeys.users.stranger.numenor];
          mainUser = "vpavliashvili";
        };
        modules = [
          ./hosts/doriath
          inputs.agenix.nixosModules.default
          inputs.i915-sriov-dkms.nixosModules.default
          inputs.midscroll.nixosModules.default

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.vpavliashvili = import ./home/users/vpavliashvili/doriath.nix;
            home-manager.extraSpecialArgs = {
              inherit inputs;
              outputs = outputs;
              sshpub =
                /*
                sshKeys.users.vpavliashvili.doriath
                */
                "tbd";
            };
          }
        ];
      };
    };
  };
}
