{ config, pkgs, lib, ... }:

{
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "terraform"
    ];

  #############################################
  ## User & Home Manager Setup
  #############################################
  home.homeDirectory = "/home/gilles";
  home.stateVersion = "24.05";

  #############################################
  ## Packages available on PATH
  #############################################
  home.packages = with pkgs; [
    azure-cli
    terraform
    kubectl
    jq
    ripgrep
    fzf
    bat
    eza
    direnv
    nerd-fonts.fira-code
  ];

  #############################################
  ## Git
  #############################################
  programs.git = {
    enable = true;
    settings = {
      user.name = "CHANGE_ME"; # override per-user
      user.email = "change_me@yourcompany.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "vim";
    };
  };

  #############################################
  ## GitHub CLI
  #############################################
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      editor = "vim";
    };
  };

  #############################################
  ## Zsh + Aliases
  #############################################
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "azure" "fzf" "direnv" ];
    };

    shellAliases = {
      ll = "eza -la";
      cat = "bat";

      # Terraform
      tf = "terraform";
      tfa = "terraform apply";
      tfp = "terraform plan";
      tfi = "terraform init";
      tfd = "terraform destroy";
      tfv = "terraform validate";
      tffm = "terraform fmt -recursive";

      # Azure CLI
      azl = "az login";
      azs = "az account set --subscription";
      azw = "az account show --query name -o tsv";

      # Git / GitHub CLI
      gs = "git status";
      gp = "git pull";
      gco = "git checkout";
      prc = "gh pr create";
      prv = "gh pr view --web";
    };

    initContent = ''
      eval "$(direnv hook zsh)"
    '';
  };

  #############################################
  ## Fish + Oh My Posh Prompt
  #############################################
  programs.fish = {
    enable = true;
    shellAliases = {
      inherit (config.programs.zsh.shellAliases)
        ll
        cat
        tf
        tfa
        tfp
        tfi
        tfd
        tfv
        tffm
        azl
        azs
        azw
        gs
        gp
        gco
        prc
        prv
        ;
    };
  };

  programs.oh-my-posh = {
    enable = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    settings = {
      "$schema" = "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json";
      version = 4;
      final_space = true;
      blocks = [
        {
          type = "prompt";
          alignment = "left";
          segments = [
            {
              type = "path";
              style = "powerline";
              powerline_symbol = "";
              foreground = "#ffffff";
              background = "#3478d4";
              template = "  {{ .Path }} ";
              options.style = "full";
            }
            {
              type = "git";
              style = "powerline";
              powerline_symbol = "";
              foreground = "#12332b";
              background = "#00bf89";
              background_templates = [
                "{{ if or .Working.Changed .Staging.Changed }}#d6db00{{ else }}#00bf89{{ end }}"
              ];
              options = {
                branch_icon = "";
                fetch_status = true;
              };
              template = " on  {{ .HEAD }}{{ if .Working.Modified }} !{{ .Working.Modified }}{{ end }}{{ if .Working.Untracked }} ?{{ .Working.Untracked }}{{ end }} ";
            }
          ];
        }
        {
          type = "prompt";
          alignment = "right";
          filler = ".";
          overflow = "hide";
          segments = [
            {
              type = "executiontime";
              style = "powerline";
              powerline_symbol = "";
              foreground = "#2e2a2a";
              background = "#dfe150";
              template = " took {{ .FormattedMs }}  ";
              options = {
                style = "round";
                threshold = 500;
              };
            }
            {
              type = "aws";
              style = "powerline";
              powerline_symbol = "";
              foreground = "#ffffff";
              background = "#4b70bc";
              template = "  {{ .Profile }}{{ if .Region }}@{{ .Region }}{{ end }} ";
              options.display_default = false;
            }
          ];
        }
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            {
              type = "text";
              style = "plain";
              foreground = "#ff4b45";
              template = "❯ ";
            }
          ];
        }
      ];
    };
  };

  #############################################
  ## GNOME Terminal / Dark Powerline
  #############################################
  programs.gnome-terminal = {
    enable = true;
    themeVariant = "dark";
    profile."4c3f8f5d-2f4e-4f0b-9d8d-1f5b8c1e6e7a" = {
      default = true;
      visibleName = "Dark Powerline";
      font = "FiraCode Nerd Font Mono 12";
      cursorShape = "block";
      colors = {
        foregroundColor = "#e6e6e6";
        backgroundColor = "#171717";
        palette = [
          "#171717"
          "#ff5f56"
          "#00bf89"
          "#d6db00"
          "#3478d4"
          "#d75fff"
          "#00bcd4"
          "#e6e6e6"
          "#5f5f5f"
          "#ff7b72"
          "#00e6a8"
          "#e7eb55"
          "#5b9cff"
          "#e18bff"
          "#5bdff0"
          "#ffffff"
        ];
      };
    };
  };

  programs.home-manager.enable = true;
}
