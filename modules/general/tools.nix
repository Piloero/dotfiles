{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    ### --------------- ###
    ###       GUI       ###
    ### --------------- ###
    wireshark
    copyq
    postman

    duckdb

    ### --------------- ###
    ###       CLI       ###
    ### --------------- ###
    rclone

    wget

    dmidecode
    netdata

    # btop
    btop-cuda
    htop

    lsyncd

    # nix
    nixfmt

    bind # nslookup

    # Linux Control tools
    smartmontools

    git # TODO move to own file with config
    gh
    # pkgs-unstable.gitbutler

    # AI tools
    pkgs-unstable.codex
    pkgs-unstable.antigravity-acp
    pkgs-unstable.antigravity-cli
    pkgs-unstable.t3code
  ];

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };
}
