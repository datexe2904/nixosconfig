{ ... }:

{
  services.xserver.enable = true;
  services.xserver.xkb.layout = "us";

  services.desktopManager.gnome.enable = true;

  programs.gamemode.enable = true;
  services.printing.enable = false;

  # Allow swaylock (Niri session) to authenticate against PAM.
  security.pam.services.swaylock = { };
}
