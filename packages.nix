{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim
    wget
    wireplumber
    nerd-fonts.jetbrains-mono
    noto-fonts-color-emoji
    networkmanagerapplet
    git
    hyprpolkitagent
    libva-utils
    intel-media-driver
    libva-vdpau-driver
    libvdpau-va-gl
    fuzzel
    xwayland-satellite
    brightnessctl
    grim
    slurp
    wl-clipboard
    corefonts
    inputs.jotty.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
