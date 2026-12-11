{ pkgs, lib, ... }:

{
  services.power-profiles-daemon.enable = lib.mkForce false;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "performance"; # êm hơn: "balance_performance"
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power"; # mượt hơn "power", vẫn tiết kiệm

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 85; # trần xung CPU khi dùng pin (trước là 70)

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1;

      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersave";

      # Never autosuspend the Bluetooth USB controller; BLE keyboards drop
      # their link otherwise (le-connection-abort-by-local on reconnect).
      USB_EXCLUDE_BTUSB = 1;

      INTEL_GPU_MIN_FREQ_ON_AC = 100;
      INTEL_GPU_MAX_FREQ_ON_AC = 1500;
      INTEL_GPU_BOOST_FREQ_ON_AC = 1500;
      INTEL_GPU_MIN_FREQ_ON_BAT = 300;
      INTEL_GPU_MAX_FREQ_ON_BAT = 1100; # trước là 800, blur/animation của compositor cần GPU thoải mái hơn
      INTEL_GPU_BOOST_FREQ_ON_BAT = 1100;
    };
  };

  # msi-ec exposes the battery charge thresholds through the ACPI battery at
  # /sys/class/power_supply/BAT1/charge_control_{start,end}_threshold.
  # Reapply 80/90 at boot so they survive firmware/EC resets. MControlCenter
  # can still change them at runtime; the next boot returns to these values.
  # TLP does not set START/STOP_CHARGE_THRESH_*, so there is a single writer.
  systemd.services.msi-battery-threshold = {
    description = "Apply MSI battery charge thresholds (80/90)";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    path = [ pkgs.coreutils ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      for _ in $(seq 1 30); do
        [ -e /sys/class/power_supply/BAT1/charge_control_end_threshold ] && break
        sleep 1
      done
      if [ -e /sys/class/power_supply/BAT1/charge_control_end_threshold ]; then
        echo 80 > /sys/class/power_supply/BAT1/charge_control_start_threshold
        echo 90 > /sys/class/power_supply/BAT1/charge_control_end_threshold
      fi
    '';
  };
}
