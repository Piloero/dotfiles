{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  stablePackages = with pkgs; [
    # FilenIO
    filen-cli
  ];

  unstablePackages = with pkgs-unstable; [
    # MEGA
    megasync
    megacmd
    # Filen 3.0.53 calls app.isUnityRunning(), missing in Electron 45.
    (filen-desktop.override { electron = electron_43; })
  ];
in
{
  environment.systemPackages = stablePackages ++ unstablePackages;
}
