{ pkgs, inputs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      jotty = inputs.jotty.packages.${final.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        doCheck = false;
        checkPhase = "";
      });
    })
  ];
  services.dbus.packages = [ pkgs.mcontrolcenter ];

  environment.systemPackages = with pkgs; [
    mcontrolcenter
    opencode
    vim
    wget
    wireplumber
    nerd-fonts.jetbrains-mono
    jetbrains-mono
    noto-fonts-color-emoji
    networkmanagerapplet
    git
    libva-utils
    intel-media-driver
    libva-vdpau-driver
    libvdpau-va-gl
    fuzzel
    corefonts
    jotty
    wezterm
    papirus-icon-theme
     ptyxis
  ];
}
