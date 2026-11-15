{ pkgs, lib, inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
  ];


  nix.settings.substituters = [ "https://cache.lantian.pub/lantian" ];
  nix.settings.trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];

  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;
  hardware.cpu.intel.updateMicrocode = true;
  services.thermald.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  boot.kernel.sysctl = {
    "vm.max_map_count" = 2147483642;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
    "vm.swappiness" = 10;
  };

  # i915 trên Iris Xe (Raptor Lake-P) hay treo cả GPU khi Panel Self Refresh /
  # Frame Buffer Compression bật, nhất là lúc có app mới tạo GL context
  # (log: "GPU HANG: ecode 12:1:...", sau đó plasmashell mất context).
  # Tắt PSR + FBC để tránh treo; đổi lại tốn thêm chút pin.
  # Xoá khi kernel/Mesa đã sửa (theo dõi https://gitlab.freedesktop.org/drm/i915/-/issues).
  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_fbc=0"
  ];
}
