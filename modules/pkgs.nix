{ inputs, pkgs, lib, ... }:

let
  # Voxtype's flake never declares `sqlite` in its build inputs, but the Rust
  # binary links -lsqlite3 (transcription-history db) → building any of its
  # buildRustPackage variants from source fails with
  # `ld.bfd: cannot find -lsqlite3`. We inject `pkgs.sqlite` into the UNWRAPPED
  # variant (where the link actually happens), then re-wrap it exactly like the
  # flake's own `vulkan` package so the runtime PATH is unchanged.
  #
  # We inject sqlite into the GPU (vulkan) build you run. If you ever want the
  # CPU (default) build, add it here the same way from `voxtype-unwrapped`.
  addSqlite = drv: drv.overrideAttrs (_final: prev: {
    buildInputs = (prev.buildInputs or []) ++ [ pkgs.sqlite ];
  });

  runtimeWrap = label: base: pkgs.symlinkJoin {
    name = "voxtype-${label}-patched";
    paths = [ base ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/voxtype \
        --prefix PATH : ${pkgs.lib.makeBinPath (with pkgs; [
          wtype dotool wl-clipboard ydotool xdotool xclip libnotify pciutils
        ])}
    '';
    meta = base.meta;
  };

  # GPU variant you actually run (vulkan).
  voxtype-vulkan-patched = runtimeWrap "vulkan"
    (addSqlite inputs.voxtype.packages.${pkgs.system}.voxtype-vulkan-unwrapped);
in
{
  # Declare `voxtype` as a real option so other modules can read config.voxtype
  # (NixOS rejects undeclared top-level attributes).
  options.voxtype = lib.mkOption {
    description = "Voxtype (vulkan/GPU, patched with sqlite) for cross-module use.";
    type = lib.types.raw;
  };
  config = {
    voxtype = voxtype-vulkan-patched;

    environment.systemPackages = with pkgs; [
      # VOXTYPE (GPU/vulkan build, patched with sqlite)
      voxtype-vulkan-patched
      wtype
      wl-clipboard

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
      vesktop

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
