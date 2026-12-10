{ pkgs-unstable, ... }:

{
  environment.systemPackages = [
    (pkgs-unstable.callPackage ../../../packages/t3code.nix { })
  ];
}
