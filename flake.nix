{
  description = "NixOS 26.11 system with Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      # Keep Home Manager's nixpkgs in sync with system's nixpkgs
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

  };

  outputs = { self, nixpkgs, home-manager, plasma-manager, ... }@inputs:
    let
      mkHost = host: hostDir: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs host; };
        system = "x86_64-linux";
        modules = [
          hostDir
          ./configuration.nix
          ./modules
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs host; };
            home-manager.sharedModules = [ plasma-manager.homeModules.plasma-manager ];
            home-manager.users.uhkay = import ./home.nix;
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        pc = mkHost "pc" ./hosts/pc;
        laptop = mkHost "laptop" ./hosts/laptop;
        laptop-2 = mkHost "laptop-2" ./hosts/laptop-2;
      };

      checks.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
        in
        {
          statix = pkgs.runCommand "statix-check" { nativeBuildInputs = [ pkgs.statix ]; } ''
            cd ${self}
            statix check .
            touch $out
          '';

          deadnix = pkgs.runCommand "deadnix-check" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
            cd ${self}
            deadnix --fail --exclude hosts/*/hardware-configuration.nix -- .
            touch $out
          '';
        };
    };
}
