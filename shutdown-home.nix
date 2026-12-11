{ ... }:

{
  xdg.configFile."systemd/user/plasma-plasmashell.service.d/override.conf".text = ''
    [Service]
    TimeoutStopSec=5s
  '';
}
