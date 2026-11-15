{ ... }:

{
  # Mặc định kernel chọn s2idle (Low-power S0 idle) vì firmware quảng cáo nó.
  # Trên máy này s2idle ăn ~2 W -> ngủ 18 h là sạch pin 37.8 Wh.
  # Ép ACPI S3 (deep sleep) thay vào đó.
  boot.kernelParams = [ "mem_sleep_default=deep" ];

  # Hibernation cần kernel biết đọc ảnh RAM từ đâu khi boot lại.
  # Đây là swap partition 24 G trên nvme0n1p8 (zram không dùng được để hibernate).
  boot.resumeDevice = "/dev/disk/by-partuuid/7b938819-b627-4db0-8061-f7547c991efb";

  # Suspend 30 phút thì tự hibernation: ngủ qua đêm vẫn không chết pin,
  # kể cả khi S3 bị firmware xử lý tệ.
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30min";
  };

  # Gập nắp / phím ngủ -> suspend rồi hibernate (thay vì suspend vô hạn).
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleSuspendKey = "suspend-then-hibernate";
  };
}
