{ config, pkgs, inputs, ... }:
{
  imports = [
    inputs.noctalia.homeModules.default
    inputs.umbriel.homeModules.default
    ./chrome-home.nix
    ./shell.nix
    ./theme-home.nix
    ./konsole-home.nix
    ./umbriel.nix
    ./noctalia-home.nix
    ./shutdown-home.nix
    ./power-home.nix
  ];

  home.username = "nixos-user";
  home.homeDirectory = "/home/nixos-user";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    spotify fastfetch gnome-tweaks fish
    discord flatpak psmisc bibata-cursors
    (onlyoffice-desktopeditors.override {
      extraFontPackages = with pkgs; [
        corefonts
        liberation_ttf
        dejavu_fonts
        noto-fonts
      ];
    })
    vlc cava cmatrix figlet htop btop
    kdePackages.fcitx5-configtool hw-probe spotify-player

    # Dev tools (chuyển từ users.users.nixos-user.packages trong configuration.nix)
    tree gcc gnumake ncurses elfutils bison flex openssl perl
  ];
  programs.home-manager.enable = true;
}
