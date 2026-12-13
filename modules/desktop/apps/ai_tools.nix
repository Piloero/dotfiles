{ pkgs-unstable, ... }:

let
  antigravity-cli = pkgs-unstable.antigravity-cli.overrideAttrs {
    version = "1.5.28";
    src = pkgs-unstable.fetchurl {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.28-5974023193100288/linux-x64/cli_linux_x64.tar.gz";
      sha512 = "011437903a2f6ecd91e7ad84730a8601429ae143efdbd3ffe1878147674bd5d083a692d6af5324dd85bb81806d7e78deacf0b97b2cb24e5a75711699597ebc11";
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
