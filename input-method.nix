{ pkgs, ... }:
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
    users = [ "nixos-user" ];
  };
}
