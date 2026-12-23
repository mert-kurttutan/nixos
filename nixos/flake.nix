{
  description = "NixOS configuration of Mert Kurttutan";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    common = {
      url = "path:./common";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.binary-flakes.follows = "binary-flakes";
    };
    binary-flakes = {
      url = "github:mert-kurttutan/binary-flakes";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    typst = {
      url = "github:mert-kurttutan/typst-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-xet.url = "github:mert-kurttutan/git-xet-nix";
    cecc-linux = {
      url = "github:mert-kurttutan/cecc-linux-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      common,
      binary-flakes,
      typst,
      git-xet,
      cecc-linux,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;
      nixosConfigurations = {
        excalibur =
          let
            username = "kmert";
            homeDirectory = "/home/${username}";
            specialArgs = { inherit username homeDirectory inputs; };
          in
          nixpkgs.lib.nixosSystem {
            inherit specialArgs;
            system = system;

            modules = [
              ./hosts/excalibur
              {
                nixpkgs.overlays = [
                  (final: prev: {
                    ltrace = prev.ltrace.overrideAttrs (_: {
                      doCheck = false;
                    });
                  })
                ];
              }
              home-manager.nixosModules.home-manager
              (
                { config, ... }:
                {
                  home-manager.useGlobalPkgs = true;
                  home-manager.useUserPackages = true;
                  home-manager.backupFileExtension = "backup";
                  home-manager.extraSpecialArgs = specialArgs // {
                    codexPackage =
                      if config.services.pipewire.enable then
                        common.packages.${system}.codexPipewire
                      else
                        binary-flakes.packages.${system}.codex;
                  };
                  home-manager.users.${username} = {
                    imports = [
                      common.homeModules.default
                      ./home-manager/home.nix
                    ];
                  };
                }
              )
            ];
          };
      };
    };
}
