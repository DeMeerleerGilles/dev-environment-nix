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
    useTheme = "montys";
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  #############################################
  ## GNOME Terminal / Everforest Dark Hard
  #############################################
  programs.gnome-terminal = {
    enable = true;
    themeVariant = "dark";
    profile."4c3f8f5d-2f4e-4f0b-9d8d-1f5b8c1e6e7a" = {
      default = true;
      visibleName = "Everforest Dark Hard";
      font = "FiraCode Nerd Font Mono 12";
      cursorShape = "block";
      colors = {
        foregroundColor = "#d3c6aa";
        backgroundColor = "#272e33";
        palette = [
          "#4b565c"
          "#e67e80"
          "#a7c080"
          "#dbbc7f"
          "#7fbbb3"
          "#d699b6"
          "#83c092"
          "#d3c6aa"
          "#5c6a72"
          "#e67e80"
          "#a7c080"
          "#dbbc7f"
          "#7fbbb3"
          "#d699b6"
          "#83c092"
          "#d3c6aa"
        ];
      };
    };
  };

  programs.home-manager.enable = true;
}