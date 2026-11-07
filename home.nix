{ config, pkgs, inputs, ... }:
{
  imports = [
    inputs.noctalia.homeModules.default
    ./chrome-home.nix
    ./shell.nix
    ./theme-home.nix
    ./hyprland.nix
    ./noctalia-home.nix
    ./shutdown-home.nix
  ];

  home.username = "nixos-user";
  home.homeDirectory = "/home/nixos-user";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    spotify fastfetch gnome-tweaks alacritty fish foot
    discord flatpak libreoffice-stable  psmisc bibata-cursors
    vlc cava cmatrix figlet htop btop
kdePackages.fcitx5-configtool     hw-probe spotify-player 
  ];
  programs.home-manager.enable = true;
}
