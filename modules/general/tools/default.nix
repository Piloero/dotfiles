{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  imports = [
    ./docker.nix
    ./lxask.nix
    ./vim.nix
    # ./python.nix
  ];

  environment.systemPackages = with pkgs; [
    ### --------------- ###
    ###       GUI       ###
    ### --------------- ###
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

    zip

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
  ];

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
}
