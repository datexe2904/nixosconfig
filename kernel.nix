{ config, pkgs, lib, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
  # ec_sys exposes /sys/kernel/debug/ec/ec0/io, which MControlCenter needs for
  # temperature/fan-curve control. write_support=1 is required for writes
  # (dangerous: raw EC access, so only MControlCenter should use it).
  boot.kernelModules = [ "msi_ec" "ec_sys" ];
  boot.extraModprobeConfig = ''
    options ec_sys write_support=1
  '';

  hardware.cpu.intel.updateMicrocode = true;
  services.thermald.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  boot.kernel.sysctl = {
    "vm.max_map_count" = 2147483642;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
    "vm.swappiness" = 10;
  };

  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_fbc=0"
  ];
}
