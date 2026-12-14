{
    description = "oriolgobat's NixOS configuration";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";

        nix-darwin = {
            url = "github:nix-darwin/nix-darwin/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        home-manager = {
            url = "github:nix-community/home-manager/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        home-manager-stable = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs-stable";
        };

        nix-homebrew.url = "github:zhaofengli/nix-homebrew";

        nixvim.url = "github:nix-community/nixvim";

        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        nixarr.url = "github:nix-media-server/nixarr";
    };

    outputs = {
        self,
        nixpkgs,
        nixpkgs-stable,
        nix-darwin,
        home-manager,
        home-manager-stable,
        nix-homebrew,
        nixvim,
        sops-nix,
        nixarr,
    }: 
    let 
        user = "oriolagobat";

        mkNixosHost = { nixpkgsInput ? nixpkgs, homeManagerInput ? home-manager, sops-nix, hostName, system, extraModules ? [ ] }:
            nixpkgsInput.lib.nixosSystem {
                inherit system;
                modules = [
                ./hosts/${hostName}/configuration.nix
                ] ++ extraModules;
                specialArgs = {
                    inherit nixvim sops-nix user hostName nixarr;
                    home-manager = homeManagerInput;
                };
            };
    in
    {
        darwinConfigurations = {
            taln = nix-darwin.lib.darwinSystem {
                system = "x86_64-darwin";
                modules = [
                    ./hosts/taln/configuration.nix
                ];
                specialArgs = { inherit home-manager nix-homebrew nixvim sops-nix user; hostName = "taln";};
            };
            lift = nix-darwin.lib.darwinSystem {
                system = "aarch64-darwin";
                modules = [
                    ./hosts/lift/configuration.nix
                ];
                specialArgs = { inherit home-manager nix-homebrew nixvim sops-nix user; hostName = "lift";};
            };
        };
        nixosConfigurations = {
            syl = mkNixosHost {
                inherit sops-nix;
                hostName = "syl";
                system = "aarch64-linux";
            };

            syl-sd = mkNixosHost {
                inherit sops-nix;
                hostName = "syl";
                system = "aarch64-linux";
                extraModules = [
                    "${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
                    { disabledModules = [ "profiles/base.nix" ]; }
                ];
            };

            urithiru = mkNixosHost {
                inherit sops-nix;
                nixpkgsInput = nixpkgs-stable;
                homeManagerInput = home-manager-stable;
                hostName = "urithiru";
                system = "x86_64-linux";
                extraModules = [
                    # Remote nh diffs require dix >= 3.0.0. NixOS 26.05 ships 1.4.2.
                    ({ pkgs, ... }: {
                        environment.systemPackages = [
                            nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.dix
                        ];
                    })
                ];
            };
        };

        packages.aarch64-darwin.syl-sd-image =
            self.nixosConfigurations.syl-sd.config.system.build.sdImage;
    };
}
