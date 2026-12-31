{ pkgs-unstable, ... }:

let
  antigravity-cli = pkgs-unstable.antigravity-cli.overrideAttrs {
    version = "1.6.7";
    src = pkgs-unstable.fetchurl {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "2de21550d8eebf98b21e7c5bbb430dadece3dc66a1ae021cab3feeab2fe42b76fc5729f446f4d7158f645225034b78465dcbdbcda4b7cab20500744de58fba6b";
    };
  };
in
{
  imports = [
    ./t3code.nix
  ];

  environment.etc."codex/config.toml".text = ''
    [features]
    daemon_auto_start = false
  '';

  environment.systemPackages = [
    (pkgs-unstable.callPackage ../../../packages/codex.nix { })
    pkgs-unstable.antigravity-acp
    antigravity-cli
  ];
}
