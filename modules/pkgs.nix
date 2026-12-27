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
      (pkgs.blender.override { cudaSupport = true; })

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
      opencode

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

      # RYO MARKET (ryoport / ryovm / ryossh) — sourced from its own flake
      # input (a self-contained Go module). Not pulled via Ryoku-dev/ryomarket
      # because that package's apps subtree imports a helpers file that no
      # Ryoku-dev/ryoku rev currently provides, so it cannot build.
      inputs.ryoport.packages.${pkgs.stdenv.hostPlatform.system}.default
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
