# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./kernel.nix
    ./input-method.nix
    ./session.nix
    ./desktop.nix
    ./boot-fs.nix
    ./hardware-media.nix
    ./packages.nix
    ./power.nix
    ./sleep.nix
  ];
  nix = {
    settings = {
      max-jobs = 1;
      cores = 12;
      sandbox = false;
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];


  system.stateVersion = "26.05";

  networking.hostName = "nixos-btw";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Ho_Chi_Minh";

  security.polkit.enable = true;
  security.rtkit.enable = true;
  services.libinput.enable = true;
  programs.niri.enable = true;
  programs.hyprland.enable = false;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos";
  };
    
  programs.zalo = {
    enable = true;
  };
  services.flatpak.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;

    extraConfig.pipewire."99-disable-x11-bell" = {
      "context.properties"."module.x11.bell" = false;
    };
  };

  users.users.datexe = {
    isNormalUser = true;
    description = "NixOS User";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" ];
  };

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
  };
  nixpkgs.overlays = [
    (final: prev: {
      dwarfs = prev.dwarfs.overrideAttrs (old: {
        env = (old.env or { }) // {
          GTEST_FILTER = "${old.env.GTEST_FILTER}:dwarfs/dwarfsextract_format_test*";
        };
      });
    })
  ];

}
