{ inputs, pkgs, lib, ... }:

{
  config = {
    environment.systemPackages = with pkgs; [
      # DEV
      neovim
      zed-editor
      python314Packages.pip
      vscode
      tableplus
      exercism

      # CLI
      curl
      nmap
      wget
      fetch
      ncdu
      btop
      nh

      # TUI
      claude-code

      # GIT
      git
      lazygit
      github-cli

      # APPS
      openrgb
      chromium
      brave-origin
      viewnior
      lact
      gpu-screen-recorder-ui
      easyeffects
      # discord - REMOVED: Managed by NixCord
      proton-vpn
      mission-center
      nwg-look
      hydralauncher
      obs-studio
      qbittorrent

      # PACKAGES
      nil
      nixd
      tumbler
      ffmpegthumbnailer
      ffmpeg-headless
      lm_sensors
      wlsunset
      lua5_1
      lua51Packages.luarocks
      vimPlugins.LazyVim
      lsp-plugins
      uv
      unzip

      # LARP
      unimatrix
      cbonsai
      lavat

      # RYO MARKET (ryoport / ryovm / ryossh) — tracked as a transitive input of ryoku
      inputs.ryoku.inputs.ryomarket.packages.${pkgs.stdenv.hostPlatform.system}.ryoport
    ];

    # STEAM WITH SLSSTEAM
    programs.steam = {
      enable = true;
      package = pkgs.steam.override {
        extraEnv = {
          LD_AUDIT = "${
            inputs.sls-steam.packages.${pkgs.stdenv.hostPlatform.system}.sls-steam
          }/library-inject.so:${
            inputs.sls-steam.packages.${pkgs.stdenv.hostPlatform.system}.sls-steam
          }/SLSsteam.so";
        };
      };
    };

    # COOLER CONTROL
    programs.coolercontrol = {
      enable = true;
    };
  };
}
