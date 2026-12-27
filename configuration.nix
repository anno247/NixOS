{ config, pkgs, inputs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./modules/fonts.nix
      ./modules/git.nix
      ./modules/nvidia.nix
      ./modules/rules.nix
      ./modules/pkgs.nix
      ./modules/nct6687.nix
      ./modules/fish.nix
      ./modules/zsh.nix
      ./modules/services.nix
      ./modules/nixcord.nix
    ];

  # Read token from local uncommitted file
  nix.settings.access-tokens = [ "github.com=${lib.strings.removeSuffix "\n" (builtins.readFile ./github-token.secret)}" ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Swap space for source builds: nix runs 12 parallel compiler jobs by
  # default, and heavy closures (e.g. the CUDA-enabled Blender chain with
  # openusd) can exceed 30 GiB of RAM.
  swapDevices = [
    {
      device = "/swapfile";
      size = 16 * 1024; # MiB = 16 GiB
    }
  ];

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Dhaka";

# Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8"; # This specifically controls the calendar layout/language
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."anno" = {
    isNormalUser = true;
    description = "ANNO";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # Switch default user shell to ZSH
  users.defaultUserShell = pkgs.zsh;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Pipewire
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Nix-LD Support
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      gnutls
      icu
      fontconfig
      fuse
      e2fsprogs
      libusb1
      libdrm
      libglvnd
      harfbuzz
      freetype
      fribidi
      libgpg-error
      gmp
      alsa-lib
      libxfixes
      libxscrnsaver
      libxtst
      wayland
      libxkbcommon
      libdecor
      dbus
      libx11
      libice
      libsm
      libxext
      libxrandr
      libxcursor
      libxi
      libxrender
      libxcb
      libjack2
      libpulseaudio
      vulkan-loader
      stdenv.cc.cc.lib
      zlib
      openssl
      glib
    ];
  };

  # Portals
  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];

    config = {
      hyprland = lib.mkForce {
        default = [ "hyprland" "gtk" ];

        "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  # Zero-maintenance: add the share picker to the PATH of every service
  # (system + user) via NixOS's defaultPath knob, so the portal finds the
  # bare-name `custom_picker_binary` in ~/.config/hypr/xdph.conf. Guarded with
  # optionals: if the picker is ever dropped from the config, this just adds
  # nothing instead of hard-failing the build.
  systemd.defaultPath =
    lib.optionals (pkgs ? hyprland-preview-share-picker)
    [ pkgs.hyprland-preview-share-picker ];

  systemd.user.services.xdg-desktop-portal-hyprland.environment = {
    QSP_THEME = "dark";
    XDPH_PICKER_DEFAULT_TAB = "window";
  };

  # Latest Linux kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # System Version
  system.stateVersion = "26.05";
}
