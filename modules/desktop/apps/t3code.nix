{ pkgs, pkgs-unstable, ... }:

{
  environment.systemPackages = [
    (pkgs-unstable.callPackage ../../../packages/t3code.nix { })
  ];

  # Runtime libraries for the Chrome Headless Shell binary downloaded by T3.
  programs.nix-ld.libraries = with pkgs; [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    libGL
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    vulkan-loader
  ];
}
