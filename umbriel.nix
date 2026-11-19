{ pkgs, config, lib, ... }:
let
  noctalia = "${config.programs.noctalia.package}/bin/noctalia";
  umbriel = "${config.programs.umbriel.package}/bin/umbriel";
in
{
  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    cliphist
    rofi
    brightnessctl
    playerctl
    # Bind SUPER+D chạy rofi trên X11 (phải bỏ WAYLAND_DISPLAY để preedit tiếng Việt hiện ngay),
    # nên app do rofi khởi chạy cũng mất WAYLAND_DISPLAY -> Chrome Wayland-only chết ngay.
    # Wrapper này trả lại WAYLAND_DISPLAY cho app, lấy từ biến môi trường mà bind đã lưu lại.
    (writeShellScriptBin "rofi-launch" ''
      exec env WAYLAND_DISPLAY="''${ROFI_APPS_WAYLAND_DISPLAY}" "$@"
    '')
  ];

  programs.umbriel = {
    enable = true;
    # Viết TOML thô để dùng được [[window_rule]] / [[layer_rule]].
    settings = ''
      # Cấu hình Umbriel, chuyển từ Hyprland.
      # Tham khảo: https://docs.noctalia.dev/umbriel/

      [general]
      autostart = [
        "noctalia",
        "systemctl --user start --no-block plasma-polkit-agent.service",
      ]
      # Không hiện bảng phím tắt mỗi lần đăng nhập.
      show_cheatsheet = false

      [appearance]
      prefer_no_csd = true
      border_width = 2
      corner_radius = 8

      [appearance.blur]
      enabled = true
      optimized = true
      passes = 2
      radius = 4
      noise = 0.02
      brightness = 0.9
      contrast = 0.9
      saturation = 1.1

      [input.keyboard]
      layout = "us"

      [input.focus]
      follows_mouse = "sloppy"

      [input.touchpad]
      natural_scroll = true

      [layout]
      mode = "scrolling"
      gap = 8
      extent_presets = [0.333, 0.5, 0.667]

      [layout.scrolling]
      default_extent_fraction = 0.5
      center_focused = "always"

      [keybinds]
      # Ứng dụng và phiên
      "Mod+Return" = { action = "spawn foot", repeat = false }
      "Mod+Q" = { action = "window-close", repeat = false }
      "Mod+M" = { action = "session-quit", repeat = false }
      "Mod+V" = { action = "window-toggle-floating", repeat = false }
      "Mod+F" = { action = "window-toggle-maximize-to-edges", repeat = false }
      "Mod+Shift+L" = { action = "spawn noctalia msg session lock", repeat = false }

      # rofi 2.1.0 không vẽ preedit lên thanh search (chỉ commit khi gặp dấu cách).
      # Chạy trên XWayland và tắt XIM để gõ là hiện ngay; đổi lại rofi không gõ được tiếng Việt.
      # rofi chọn backend theo WAYLAND_DISPLAY, nên phải bỏ biến đó -> app con cũng mất nó.
      # Vì vậy lưu lại vào ROFI_APPS_WAYLAND_DISPLAY, rofi-launch sẽ trả lại cho app.
      "Mod+D" = { action = 'spawn ROFI_APPS_WAYLAND_DISPLAY="$WAYLAND_DISPLAY" env -u WAYLAND_DISPLAY XMODIFIERS=@im=none rofi -show drun -run-command "rofi-launch {cmd}"', repeat = false }

      # Noctalia IPC (theo tutorial Umbriel)
      "Mod+Space" = { action = "spawn noctalia msg panel-toggle launcher", repeat = false }
      "Mod+S" = { action = "spawn noctalia msg panel-toggle control-center", repeat = false }
      "Mod+Comma" = { action = "spawn noctalia msg settings-toggle", repeat = false }
      "Alt+Tab" = { action = "spawn noctalia msg window-switcher hold", repeat = false }
      "Alt+Shift+Tab" = { action = "spawn noctalia msg window-switcher hold reverse", repeat = false }
      "Mod+Shift+A" = { action = "spawn noctalia msg screenshot-annotate", repeat = false }
      "Mod+Ctrl+A" = { action = "spawn noctalia msg annotate", repeat = false }

      # Chụp màn hình: chọn vùng, lưu vào ~/Pictures/Screenshots và copy vào clipboard
      "Print" = { action = 'spawn mkdir -p "$HOME/Pictures/Screenshots"; f="$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"; g=$(slurp) && grim -g "$g" "$f" && wl-copy < "$f"', repeat = false }
      "Shift+Print" = { action = 'spawn mkdir -p "$HOME/Pictures/Screenshots"; f="$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"; grim "$f" && wl-copy < "$f"', repeat = false }

      # Âm lượng / độ sáng (giữ hoạt động khi khóa màn hình)
      "XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up", allow_when_locked = true }
      "XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down", allow_when_locked = true }
      "XF86AudioMute" = { action = "spawn noctalia msg volume-mute", allow_when_locked = true }
      "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up", allow_when_locked = true }
      "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down", allow_when_locked = true }

      # Di chuyển focus / cột (giữ thói quen Hyprland: Mod+J/L đổi chỗ cột)
      "Mod+Left" = "window-focus-left"
      "Mod+Right" = "window-focus-right"
      "Mod+Up" = "window-focus-up"
      "Mod+Down" = "window-focus-down"
      "Mod+J" = "column-move-left"
      "Mod+L" = "column-move-right"

      # Workspace
      "Mod+1" = "workspace-switch 1"
      "Mod+2" = "workspace-switch 2"
      "Mod+3" = "workspace-switch 3"
      "Mod+4" = "workspace-switch 4"
      "Mod+5" = "workspace-switch 5"
      "Mod+Shift+1" = "window-move-to-workspace 1"
      "Mod+Shift+2" = "window-move-to-workspace 2"
      "Mod+Shift+3" = "window-move-to-workspace 3"
      "Mod+Shift+4" = "window-move-to-workspace 4"
      "Mod+Shift+5" = "window-move-to-workspace 5"

      # Overview và passthrough phím cho game
      "Mod+O" = { action = "overview-toggle", repeat = false }
      "Mod+Shift+Escape" = { action = "shortcuts-inhibit-toggle", allow_when_inhibited = true, repeat = false }

      # Cửa sổ Noctalia mở dạng nổi, kích thước cố định
      [[window_rule]]
      blur = true
      blur_optimized = true

      [[window_rule]]
      match.app_id = '^dev[.]noctalia[.]Noctalia$'
      default_floating = true
      default_floating_size_px = { width = 1080, height = 920 }

      [[window_rule]]
      match.app_id = '^dev[.]noctalia[.]UmbrielSharePicker$'
      default_floating = true
      default_floating_size_px = { width = 800, height = 600 }

      # Giống fullscreen_on_one_column của Hyprland: cột duy nhất chiếm hết bề ngang.
      [[window_rule]]
      match.is_alone = true
      default_scrolling_extent = 1.0

      # Blur cho bar / panel / dock / notification / OSD của Noctalia
      [[layer_rule]]
      match.namespace = '^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^"]*)$'
      blur = true
      blur_ignore_alpha = 0.5
      blur_popups = true

      # Panel/dock/notification/OSD nằm trên cửa sổ -> blur nội dung sống phía sau.
      [[layer_rule]]
      match.namespace = '^noctalia-(notification|dock|panel|attached-panel|osd)$'
      blur_optimized = false
    '';
  };

  # Thay hypridle: khóa sau 5 phút, tắt màn hình sau 10 phút, khóa trước khi ngủ.
  services.swayidle = {
    enable = true;
    systemdTargets = [ "graphical-session.target" ];
    timeouts = [
      {
        timeout = 300;
        command = "${noctalia} msg session lock";
      }
      {
        timeout = 600;
        command = "${umbriel} msg dpms-off";
        resumeCommand = "${umbriel} msg dpms-on";
      }
    ];
    events = {
      before-sleep = "${noctalia} msg session lock";
    };
  };
}
