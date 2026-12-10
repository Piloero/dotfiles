{ pkgs-unstable, ... }:

{
  imports = [
    ./t3code.nix
  ];

  environment.systemPackages = with pkgs-unstable; [
    codex
    antigravity-acp
    antigravity-cli
  ];
}
