{ ... }:

{
  programs.noctalia = {
    enable = true;
    systemd.enable = false; 
    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };
      launch_apps_as_systemd_services = true;
    };
  };
}
