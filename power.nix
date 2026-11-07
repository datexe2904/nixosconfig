{ pkgs, lib, ... }:

{
  services.power-profiles-daemon.enable = lib.mkForce false;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "performance"; # êm hơn: "balance_performance"
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power"; # hoặc "balance_power" nếu muốn đỡ hụt hiệu năng

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 70; # giới hạn tối đa 70% xung CPU khi dùng pin để mát hơn

      # Ngắt nguồn các thiết bị PCIe/USB không dùng tới khi rút sạc
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersave";

      # GPU tích hợp Intel (dải phần cứng: 100-1500 MHz, xem `tlp-stat -g`)
      INTEL_GPU_MIN_FREQ_ON_AC = 100;
      INTEL_GPU_MAX_FREQ_ON_AC = 1500; # trần phần cứng = unlocked
      INTEL_GPU_BOOST_FREQ_ON_AC = 1500;
      INTEL_GPU_MIN_FREQ_ON_BAT = 300;
      INTEL_GPU_MAX_FREQ_ON_BAT = 800;
    };
  };
}
