{ config, pkgs, ... }:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # general stuff
    ../../modules/general/default.nix
    # desktop specific
    ../../modules/desktop/default.nix
    # gaming stuff
    ../../modules/gaming/gaming.nix
    # ../../modules/gaming/wivrn.nix
    # ../../modules/gaming/alvr.nix
    # nvidia
    ../../modules/desktop/nvidia.nix
    # apps
    ../../modules/desktop/apps/easyeffects.nix
  ];

  fileSystems."/mnt/hdd1t" = {
    device = "/dev/disk/by-uuid/3626371b-181f-42fa-8b05-ceab8152d3ad";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail" # Prevents boot hang if the drive is missing
      "user"
      "exec"
      "x-gvfs-show" # Gnome Virtual file system show device
    ];
  };

  # fileSystems."/mnt/512ssd" = {
  #   device = "/dev/disk/by-uuid/6bdff31f-27d2-47b6-acc3-f44352b1c23a";
  #   fsType = "ext4";
  #   options = [
  #     "defaults"
  #     "nofail" # Prevents boot hang if the drive is missing
  #     "user"
  #     "x-gvfs-show" # Gnome Virtual file system show device
  #     "exec"
  #   ];
  # };

  boot.kernelModules = [
    "nct6775" # Common for older/mid-range MSI boards
    "nct6683" # Common for newer MSI/ASUS boards (supports NCT6687)
    "i2c-dev" # Allows user-space tools to talk to the I2C bus
  ];

  # get totem (gnome videos) to work
  environment.variables.GDK_GL = "gles";

  # hardware.graphics.enable = true;

  # Bootloader.
  boot.loader = {
    timeout = 5;

    systemd-boot = {
      enable = true;

      windows."11" = {
        title = "Windows 11";
        efiDeviceHandle = "HD1b";
        sortKey = "z_windows";
      };

      edk2-uefi-shell.enable = false;
    };

    efi.canTouchEfiVariables = true;
  };

  networking.hostName = "saturn";
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  users.defaultUserShell = pkgs.zsh;
  environment.shells = with pkgs; [ zsh ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.piloero = {
    isNormalUser = true;
    description = "piloero";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "wireshark"
    ];
    packages = with pkgs; [ ];
    useDefaultShell = true;
  };
  virtualisation.docker.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
