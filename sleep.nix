{ ... }:

{
  boot.kernelParams = [ "mem_sleep_default=deep" ];

  boot.resumeDevice = "/dev/disk/by-uuid/08a31239-1f70-4241-91df-6eb425b266ea";

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30min";
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleSuspendKey = "suspend-then-hibernate";
  };
}
