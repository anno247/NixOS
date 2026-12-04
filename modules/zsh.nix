{ pkgs, lib, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestions = {
      enable = true;
      strategy = [ "history" "completion" ];
    };

    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --long --header --icons --group-directories-first";
      ll = "eza --long --all --header --icons --group-directories-first";
      la = "eza --all --header --icons --group-directories-first";
    };

    interactiveShellInit = lib.mkMerge [
      ''
        eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"

        ryoku-fastfetch() {
          clear
          command ryoku-fastfetch "$@"
        }

        if (( $+commands[ryoku-fastfetch] )); then
          ryoku-fastfetch
        fi

        rebuild() {
          sudo -v
          sudo nixos-rebuild switch --flake /etc/nixos#nixos && echo "Rebuild Complete!"
        }

        update-flake() {
          sudo -v
          sudo nix-channel --update
          sudo nix flake update --flake /etc/nixos && echo "Flake Updated!"
        }

        update() {
          sudo -v
          ryoku status
          ryoku update
          sudo nix-channel --update
          sudo nix flake update --flake /etc/nixos
          sudo nixos-rebuild switch --flake /etc/nixos#nixos && echo "Update Complete!"
        }

        clean() {
          sudo -v
          sudo rm -rf /var/lib/systemd/coredump/*
          sudo rm -rf ~/.local/share/Steam/appcache/librarycache/*
          sudo nix-collect-garbage -d
          sudo nh clean all
          nix-store --optimise && echo "Nix garbage collection complete!"
        }

        gen() {
          nixos-rebuild list-generations
        }

        nixos() {
          cd /etc/nixos
        }

        modules() {
          cd /etc/nixos/modules
        }

        nixfl() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos
        }

        config() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/configuration.nix
        }

        flake() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/flake.nix
        }

        home() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/home.nix
        }

        pkgs() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/modules/pkgs.nix
        }

        services() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/modules/services.nix
        }

        nixcord() {
          sudo -E XDG_CACHE_HOME=/root/.cache XDG_STATE_HOME=/root/.local/state XDG_DATA_HOME=/root/.local/share XDG_CONFIG_HOME=/root/.config nvim /etc/nixos/modules/nixcord.nix
        }

        larp() {
          fetch --infinite --shading-mode sextants
        }

        ch() {
          chmod +x "$@"
        }

        perm() {
          if [[ $# -ne 1 || ! -d "$1" ]]; then
            echo "Usage: perm <directory>"
            return 1
          fi

          local dir
          dir="$(realpath -e -- "$1")" || return 1

          # Avoid accidentally changing critical directories
          case "$dir" in
            /|/home|"$HOME"|/nix|/nix/store/*)
              echo "Refusing to modify protected directory: $dir"
              return 1
              ;;
          esac

          sudo chown -R anno:users -- "$dir" &&
          sudo chmod -R u+rwX -- "$dir" &&
          echo "Permissions fixed: $dir"
        }
      ''

      (lib.mkAfter ''
        _zsh_autosuggest_strategy_validated() {
          _zsh_autosuggest_strategy_history "$1"

          local cmd="$suggestion"
          if [[ "$cmd" == (cd|pushd)\ * ]]; then
            local dir="''${cmd#* }"
            dir="''${(Q)dir}"
            dir="''${dir/#\~/$HOME}"
            if [[ "$dir" != "-" && ! -d "$dir" ]]; then
              suggestion=""
            fi
          fi
        }

        ZSH_AUTOSUGGEST_STRATEGY=(validated completion)
      '')
    ];

    promptInit = ''
      eval "$(${pkgs.starship}/bin/starship init zsh)"
    '';

    histSize = 10000;
    histFile = "$HOME/.zsh_history";
  };

  users.users.anno.shell = pkgs.zsh;

  environment.localBinInPath = true;
}
