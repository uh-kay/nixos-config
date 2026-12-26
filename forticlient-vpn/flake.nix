{
  description = "Fortinet FortiClient VPN (free VPN-only edition) for NixOS on x86_64-linux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      forticlient-vpn = pkgs.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        inherit forticlient-vpn;
        default = forticlient-vpn;
      };

      overlays = {
        forticlient-vpn = final: _prev: {
          forticlient-vpn = final.callPackage ./package.nix { };
        };
        default = self.overlays.forticlient-vpn;
      };

      nixosModules = {
        forticlient-vpn = import ./module.nix;
        default = self.nixosModules.forticlient-vpn;
      };

      checks.${system} =
        let
          moduleEval = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              self.nixosModules.default
              {
                nixpkgs.config.allowUnfree = true;
                boot.loader.grub.enable = false;
                fileSystems."/" = {
                  device = "/dev/null";
                  fsType = "ext4";
                };
                system.stateVersion = "26.11";
                services.forticlient-vpn.enable = true;
              }
            ];
          };
        in
        {
          inherit forticlient-vpn;

          nixos-module-eval = pkgs.runCommand "forticlient-vpn-module-eval" { } ''
            test "${moduleEval.config.systemd.services.forticlient.serviceConfig.ExecStart}" = "/opt/forticlient/fctsched"
            test "${toString moduleEval.config.programs.nix-ld.enable}" = "1"
            test -n "${toString (builtins.length moduleEval.config.programs.nix-ld.libraries)}"
            test -n "${toString (builtins.length moduleEval.config.environment.systemPackages)}"
            test -n "${moduleEval.config.system.activationScripts.forticlient-vpn.text}"
            touch "$out"
          '';
        };
    };
}
