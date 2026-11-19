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

      # Cho phép turbo khi dùng pin; trần xung ở trên vẫn giới hạn mức tối đa
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1;

      # Ngắt nguồn các thiết bị PCIe/USB không dùng tới khi rút sạc
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersave";

      # GPU tích hợp Intel (dải phần cứng: 100-1500 MHz, xem `tlp-stat -g`)
      INTEL_GPU_MIN_FREQ_ON_AC = 100;
      INTEL_GPU_MAX_FREQ_ON_AC = 1500;
      INTEL_GPU_BOOST_FREQ_ON_AC = 1500;
      INTEL_GPU_MIN_FREQ_ON_BAT = 300;
      INTEL_GPU_MAX_FREQ_ON_BAT = 1100; # trước là 800, blur/animation của compositor cần GPU thoải mái hơn
      INTEL_GPU_BOOST_FREQ_ON_BAT = 1100;
    };
  };
}
