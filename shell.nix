{ pkgs, ... }:

{
  programs.bash = {
    enable = true;
    initExtra = ''
      if [[ $- == *i* ]]
      then
        exec zsh
      fi
    '';
  };

  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autocd = true;
    defaultKeymap = "emacs";

    autosuggestion = {
      enable = true;
      strategy = [ "history" "completion" ];
    };

    syntaxHighlighting = {
      enable = true;
      styles = {
        command = "fg=green";
        unknown-token = "fg=red";
      };
    };

    historySubstringSearch = {
      enable = true;
      searchUpKey = [ "^[[A" "^P" ];
      searchDownKey = [ "^[[B" "^N" ];
    };

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = true;
      share = true;
      extended = true;
    };

    setOptions = [
      "AUTO_PUSHD"
      "PUSHD_IGNORE_DUPS"
      "INTERACTIVE_COMMENTS"
      "EXTENDED_GLOB"
    ];

    shellAliases = {
      btw = "echo 'I Use NixOS By The Way!'";
      fetch = "fastfetch";
    };

    shellGlobalAliases = {
      G = "| grep";
      L = "| less";
    };

    sessionVariables = {
      EDITOR = "nano";
    };

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "zsh-nix-shell";
        src = pkgs.zsh-nix-shell;
        file = "share/zsh-nix-shell/nix-shell.plugin.zsh";
      }
    ];

    # Bản home-manager cũ dùng initExtra thay cho initContent
    initContent = ''
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':completion:*' menu select
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

      bindkey '^[[1;5C' forward-word
      bindkey '^[[1;5D' backward-word
      bindkey '^[[3~' delete-char
    '';
  };

  home.sessionPath = [ "$HOME/.local/bin" ];

  # ── Theme prompt ──────────────────────────
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
      directory = {
        truncation_length = 3;
        truncation_symbol = "…/";
      };
      nix_shell = {
        symbol = " ";
        format = "via [$symbol$state]($style) ";
      };
      git_branch.symbol = " ";
    };
  };

  # ── Công cụ đi kèm ────────────────────────
  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.fzf = {
    enable = true;
    colors = {
      "bg+" = "#313244";
      "fg+" = "#cdd6f4";
      hl = "#f38ba8";
    };
  };

  programs.eza.enable = true;

  programs.bat = {
    enable = true;
    config.theme = "TwoDark";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    fastfetch
    ripgrep
    fd
    nerd-fonts.jetbrains-mono
  ];
}
