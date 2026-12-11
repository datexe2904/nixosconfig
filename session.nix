{ lib, inputs, ... }:

{
  imports = [ inputs.mangowm.nixosModules.mango ];

  programs.mango.enable = true;

  programs.dux-shell = {
    enable = true;
    systemd.target = "mango-session.target";
  };

  services.displayManager = {
    gdm.enable = true;
    defaultSession = lib.mkForce null;
  };
}
