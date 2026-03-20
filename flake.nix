# jcekstrom flake.nix
# Unified flake managing:
#   nixosConfigurations  — ora (Framework 13 AMD), lima-vm (colima/lima dev VM)
#   darwinConfigurations — RESML-CT2334DN6X (macOS work laptop)
#   homeConfigurations   — jce (standalone), ssm-user (AWS SSM)
{
  description = "jcekstrom system configurations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim-config = {
      url = "github:jcekstrom/nixvim-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-lima = {
      url = "github:nixos-lima/nixos-lima";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      nix-darwin,
      nixos-hardware,
      nixvim-config,
      nixos-generators,
      ...
    }:
    let
      # Helper: build unstable pkgs for a given system
      unstableFor = system: import nixpkgs-unstable { inherit system; config.allowUnfree = true; };

      # extraSpecialArgs shared by all home-manager configurations
      hmSpecialArgs =
        system:
        let
          unstable = unstableFor system;
        in
        {
          inherit inputs system nixvim-config unstable;
        };
    in
    {
      # ------------------------------------------------------------------ #
      # NixOS configurations
      # ------------------------------------------------------------------ #
      nixosConfigurations = {

        # Framework 13-inch 7040 AMD — primary Linux workstation
        ora = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
              nixpkgs.config.permittedInsecurePackages = [ "electron-39.8.10" ];
            }
            ./hosts/ora/default.nix
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "bak";
                extraSpecialArgs =
                  (hmSpecialArgs "x86_64-linux")
                  // {
                    userinfo = {
                      username = "jce";
                      homedir = "/home/jce";
                    };
                  };
                users.jce = { imports = [ ./home ]; };
              };
            }
          ];
        };

        # lima/colima development VM — full jce profile in a NixOS VM (x86_64)
        lima-vm = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.config.allowUnfree = true; }
            ./hosts/lima-vm/default.nix
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs =
                  (hmSpecialArgs "x86_64-linux")
                  // {
                    userinfo = {
                      username = "jce";
                      homedir = "/home/jce";
                    };
                  };
                users.jce = { imports = [ ./home ]; };
              };
            }
          ];
        };

        # lima/colima development VM — full jce profile in a NixOS VM (aarch64)
        # Built on Apple Silicon Mac via nix.linux-builder; use make build-lima-aarch64
        lima-vm-aarch64 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.config.allowUnfree = true; }
            ./hosts/lima-vm/default.nix
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs =
                  (hmSpecialArgs "aarch64-linux")
                  // {
                    userinfo = {
                      username = "jce";
                      homedir = "/home/jce";
                    };
                  };
                users.jce = { imports = [ ./home ]; };
              };
            }
          ];
        };
      };

      # ------------------------------------------------------------------ #
      # nix-darwin configurations
      # ------------------------------------------------------------------ #
      darwinConfigurations = {

        # macOS work laptop
        "RESML-CT2334DN6X" = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            { nixpkgs.config.allowUnfree = true; }
            ./hosts/work-mac/default.nix
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs =
                  (hmSpecialArgs "aarch64-darwin")
                  // {
                    userinfo = {
                      username = "jekstr928@cable.comcast.com";
                      homedir = "/Users/jekstr928@cable.comcast.com";
                    };
                  };
                users."jekstr928@cable.comcast.com" = import ./home;
              };
            }
          ];
        };
      };

      # ------------------------------------------------------------------ #
      # Standalone home-manager configurations
      # (for contexts without a full NixOS/darwin system config)
      # ------------------------------------------------------------------ #
      homeConfigurations = {

        "jce" =
          let
            system = "x86_64-linux";
            pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
            userinfo = {
              username = "jce";
              homedir = "/home/jce";
            };
          in
          home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [ ./home ];
            extraSpecialArgs = (hmSpecialArgs system ) // { inherit userinfo; };
          };

        "ssm-user" =
          let
            system = "x86_64-linux";
            pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
            unstable = unstableFor system;
            userinfo = {
              username = "ssm-user";
              homedir = "/home/ssm-user";
            };
          in
          home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [ ./home ];
            extraSpecialArgs = {
              inherit inputs system userinfo nixvim-config unstable;
            };
          };
      };

      # ------------------------------------------------------------------ #
      # Package outputs — Lima VM qcow2 images
      # Build x86_64 on ora:   make build-lima-x86_64
      # Build aarch64 on Mac:  make build-lima-aarch64
      # ------------------------------------------------------------------ #
      # ------------------------------------------------------------------ #
      # Package outputs — Lima VM qcow2 images
      # Only aarch64 is exposed as a flake output (built on Mac via linux-builder).
      # x86_64 is built on ora via: make build-lima-x86_64
      # ------------------------------------------------------------------ #
      packages =
        let
          limaVmModules = system: [
            ./hosts/lima-vm/default.nix
            {
              home-manager.extraSpecialArgs =
                (hmSpecialArgs system)
                // {
                  userinfo = {
                    username = "jce";
                    homedir = "/home/jce";
                  };
                };
            }
          ];
        in
        {
          aarch64-linux.lima-vm-img = nixos-generators.nixosGenerate {
            pkgs = import nixpkgs { system = "aarch64-linux"; config.allowUnfree = true; };
            specialArgs = { inherit inputs; };
            modules = limaVmModules "aarch64-linux";
            format = "qcow-efi";
          };
        };
    };
}
