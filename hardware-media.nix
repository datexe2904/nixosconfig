{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };

  environment.variables.LIBVA_DRIVERS_PATH = "/run/opengl-driver/lib/dri";

  environment.sessionVariables = {
    NIXOS_OZONE_PLATFORM = "wayland";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    SDL_VIDEODRIVER = "wayland";
    LIBVA_DRIVER_NAME = "iHD";
  };

  hardware.bluetooth = {
    enable = true;
    # BLE keyboards reconnect more reliably when BlueZ keeps retrying and
    # re-pairs "Just Works" devices without asking for confirmation again.
    settings = {
      General.JustWorksRepairing = "always";
      Policy = {
        ReconnectAttempts = 7;
        ReconnectIntervals = "1,2,4,8,16,32,64";
      };
    };
    # HID over Bluetooth (BLE HOG and classic HIDP) is delivered through
    # /dev/uhid, so use the userspace HID implementation.
    input.General.UserspaceHID = true;
  };
  services.blueman.enable = true;
  services.upower.enable = true;

  # uhid powers HID-over-Bluetooth (BLE keyboards/mice); hidp covers classic.
  boot.kernelModules = [ "uhid" "hidp" ];

  # btusb autosuspend makes BLE keyboards connect then drop after a few
  # seconds of idle. Keep the Bluetooth USB controller always on.
  boot.extraModprobeConfig = ''
    options btusb enable_autosuspend=0
  '';
}
