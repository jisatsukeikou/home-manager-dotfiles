{ config, pkgs, inputs, ... }:
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "ophanimous";
  home.homeDirectory = "/home/ophanimous";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "24.11";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  imports = [
    inputs.caelestia-shell.homeManagerModules.default
    ./dunst.nix
    ./hypr/land.nix
    ./hypr/idle.nix
    ./hypr/lock.nix
    ./hypr/paper.nix
    ./hypr/toolkit.nix
    ./nvim.nix
    ./rofi.nix
    ./swayosd.nix
    ./uwsm.nix
    ./wezterm.nix
    ./waybar.nix
    # catppuccin.homeManagerModules.catppuccin
  ];

  targets.genericLinux.enable = true;

  home.sessionVariables = {
    ANDROID_HOME = "${config.home.homeDirectory}/Android/Sdk";
    ANDROID_JAVA_HOME = pkgs.jdk.home;
    NH_HOME_FLAKE = "${config.xdg.configHome}/home-manager";
    QT_QPA_PLATFORMTHEME = "kde";
  };

  # Packages that should be installed to the user profile.
  home.packages = with pkgs; [
    #discord
    ayugram-desktop
    brightnessctl
    cameractrls-gtk4
    dunst
    fastfetch
    grc
    grim
    jdk
    keepass
    kitty
    libreoffice
    pavucontrol
    pinta
    prismlauncher
    slurp
    swappy
    vscode-fhs
    wezterm
    wl-clipboard
    zulip
  ];

  # Let Home Manager install and manage itself.
  programs = {
    home-manager.enable = true;

    caelestia = {
      enable = true;
      cli.enable = true;
      # Start manually while Waybar, Dunst and SwayOSD are in use.
      systemd.enable = false;
    };

    fish = {
      enable = true;
      interactiveShellInit = ''
        set fish_greeting
      '';
      shellAliases = {
        cls = "clear";
      };
      functions = {
      };
      plugins = [
        {
          name = "grc";
          src = pkgs.fishPlugins.grc.src;
        }
        {
          name = "bobthefisher";
          src = pkgs.fishPlugins.bobthefisher.src;
        }
        {
          name = "you-should-use";
          src = pkgs.fishPlugins.fish-you-should-use.src;
        }
        {
          name = "colored-man-pages";
          src = pkgs.fishPlugins.colored-man-pages.src;
        }
      ];
    };

    mpv = {
      enable = true;
    };

    librewolf = {
      enable = true;
    };

    rofi = {
      enable = true;
      package = pkgs.rofi.override { plugins = [ pkgs.rofi-emoji ]; };
    };

    yazi = {
      enable = true;
      shellWrapperName = "y";
      settings = {
        preview = {
          max_width = 3840;
          max_height = 2160;
          # ueberzug_scale = 1;
        };
      };
    };
  };

  services = {
    cliphist.enable = true;
    easyeffects.enable = true;
    gnome-keyring = {
      enable = true;
      components = [ "secrets" "pkcs11" ];
    };
    hyprpolkitagent.enable = true;
  };
}
