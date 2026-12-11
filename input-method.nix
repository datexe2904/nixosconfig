{ pkgs, inputs, ... }:
{
  environment.sessionVariables = {
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };
  hardware.uinput.enable = true;
  services.udev.extraRules = ''
    SUBSYSTEM=="misc", KERNEL=="uinput", MODE="0660", GROUP="input", OPTIONS+="static_node=uinput"
  '';

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = with pkgs; [
        fcitx5-gtk
        fcitx5-bamboo
      ];
      waylandFrontend = true;
    };
  };

  services.fcitx5-lotus = {
    enable = true;
    # The dev flake's release package still points at the v7.0.3 tag;
    # fcitx5-lotus-head builds the checked-out source (7.1.0 + GNOME/ibus fixes).
    package = inputs.fcitx5-lotus.packages.${pkgs.stdenv.hostPlatform.system}.fcitx5-lotus-head;
    users = [ "datexe" ];
  };
}
