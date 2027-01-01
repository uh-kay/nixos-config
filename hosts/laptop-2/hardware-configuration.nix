# Placeholder hardware configuration for laptop-2.
# Replace this file with the output of `nixos-generate-config` (or
# `/etc/nixos/hardware-configuration.nix`) from the target machine before
# switching to this host.
{ lib, ... }:

{
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
