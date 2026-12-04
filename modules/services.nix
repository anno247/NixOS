{ config, lib, pkgs, inputs, ... }:

{
  services.flatpak.enable = true;
  services.gvfs.enable = true;

  # Disable Speechd
  services.speechd.enable = false;

  # Explicit Pipewire
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # AppImage Support
  programs.appimage = {
    enable = true;
    binfmt = false;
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

  systemd.user.services.voxtype = {
    description = "Voxtype push-to-talk voice-to-text daemon";
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      # Use the patched build (pkgs.sqlite added) exposed by pkgs.nix as config.voxtype.
      ExecStart = "${config.voxtype}/bin/voxtype daemon";
      Restart = "no";
      RuntimeDirectory = "voxtype";
    };
    # Add wtype, dotool, wl-clipboard so the output drivers can be found
    environment.PATH = lib.mkForce
      "${pkgs.wtype}/bin:${pkgs.dotool}/bin:${pkgs.wl-clipboard}/bin:${pkgs.ydotool}/bin:${pkgs.xclip}/bin:/run/current-system/sw/bin";
  };

  systemd.services.fix-ryoku-permissions = {
    description = "Ensure Ryoku config directory has correct permissions";

    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
      mkdir -p /etc/nixos/config/ryoku
      chown anno:users /etc/nixos/config/ryoku
      chmod 0755 /etc/nixos/config/ryoku
    '';
  };

  systemd.services.fix-easyeffects-permissions = {
    description = "Ensure easyeffects config directory has correct permissions";

    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
      chown -R anno:users /etc/nixos/config/easyeffects
      chmod -R u+rwX /etc/nixos/config/easyeffects
    '';
  };


  systemd.services.fix-git-permissions = {
    description = "Ensure NixOS Git directory has correct permissions";

    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
      chown -R anno:users /etc/nixos/.git
      chmod -R u+rwX /etc/nixos/.git
    '';
  };

  systemd.services.fix-nvim-permissions = {
    description = "Ensure NixOS Nvim directory has correct permissions";

    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
    };

    script = ''
      set -eu

      # Ensure Neovim directories exist
      install -d -o anno -g users -m 0755 \
        /home/anno/.local/state \
        /home/anno/.local/share/nvim \
        /home/anno/.cache/nvim

      # Fix ownership and permissions
      for dir in \
        /home/anno/.local/state \
        /home/anno/.local/share/nvim \
        /home/anno/.cache/nvim \
        /etc/nixos/config/nvim
      do
        if [ -d "$dir" ]; then
          chown -R anno:users "$dir"
          chmod -R u+rwX "$dir"
        fi
      done
    '';
  };


  systemd.user.services.sync-ryoku = {
    description = "Sync Ryoku config to NixOS";

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
      set -euo pipefail

      LOCAL="$HOME/.config/ryoku"
      BACKUP="/etc/nixos/config/ryoku"

      # If the local Ryoku config does not exist or is empty,
      # restore it from the NixOS repository.
      if [ ! -d "$LOCAL" ] || [ -z "$(find "$LOCAL" -mindepth 1 -print -quit)" ]; then
        echo "Local Ryoku config is missing or empty."
        echo "Restoring from NixOS..."

        mkdir -p "$LOCAL"

        ${pkgs.rsync}/bin/rsync -a \
          "$BACKUP/" \
          "$LOCAL/"

        exit 0
      fi

      # Local configuration exists, so it is the source of truth.
      # Never delete anything from the NixOS repository.
      echo "Syncing local Ryoku config to NixOS..."

      ${pkgs.rsync}/bin/rsync -a \
        "$LOCAL/" \
        "$BACKUP/"

      echo "Ryoku synchronization complete."
    '';
  };

  systemd.user.timers.sync-ryoku = {
    description = "Periodically sync Ryoku config";

    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "30min";
    };

    wantedBy = [ "timers.target" ];
  };
}
