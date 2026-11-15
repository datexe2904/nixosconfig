{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    cliphist
    rofi
    brightnessctl
    playerctl
    hyprpicker
    hyprcursor
    hyprsunset
    pyprland
    # Bind SUPER+D chạy rofi trên X11 (phải bỏ WAYLAND_DISPLAY để preedit tiếng Việt hiện ngay),
    # nên app do rofi khởi chạy cũng mất WAYLAND_DISPLAY -> Chrome Wayland-only chết ngay.
    # Wrapper này trả lại WAYLAND_DISPLAY cho app, lấy từ biến môi trường mà bind đã lưu lại.
    (writeShellScriptBin "rofi-launch" ''
      exec env WAYLAND_DISPLAY="''${ROFI_APPS_WAYLAND_DISPLAY}" uwsm app -- "$@"
    '')
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    systemd.enable = false; # đã dùng UWSM nên không để HM tự quản lý bằng systemd
    configType = "lua";
    settings = { };
    extraConfig = ''
      local mod = "SUPER"
      local terminal = "foot"

      -- Chạy app trong scope systemd riêng (qua UWSM), không nằm chung cgroup với compositor
      local function app(cmd)
        return hl.dsp.exec_cmd("uwsm app -- " .. cmd)
      end

      -- Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user start --no-block hypridle.service")
  hl.exec_cmd("uwsm app -- noctalia")
  hl.exec_cmd("systemctl --user start --no-block hyprpolkitagent.service")
end)
      -- Monitor: ép scale = 1
      hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = 1,
      })

      hl.window_rule({
        match = { class = "dev.noctalia.Noctalia" },
        float = true,
        size = { 1080, 920 },
      })

      hl.config({
        general = {
          gaps_in     = 4,
          gaps_out    = 8,
          border_size = 2,
          layout      = "scrolling",
        },

        scrolling = {
          column_width             = 0.5,
          fullscreen_on_one_column = true,
          focus_fit_method         = 1,
          follow_focus             = true,
          wrap_focus               = true,
          direction                = "right",
        },

        decoration = {
          rounding = 8,
          blur = {
            enabled = true,
            size    = 4,
            passes  = 2,
          },
        },

        animations = {
          enabled = true,
        },

        input = {
          kb_layout    = "us",
          follow_mouse = 1,
          touchpad = {
            natural_scroll = true,
          },
        },
      })

      -- Keybindings
      hl.bind(mod .. " + Return", app(terminal))
      hl.bind(mod .. " + Q", hl.dsp.window.close())
      hl.bind(mod .. " + M", hl.dsp.exec_cmd("uwsm stop")) -- thoát session sạch qua UWSM
      hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
      -- rofi 2.1.0 không vẽ preedit lên thanh search (chỉ commit khi gặp dấu cách).
      -- Chạy trên XWayland và tắt XIM để gõ là hiện ngay; đổi lại rofi không gõ được tiếng Việt.
      -- rofi chọn backend theo WAYLAND_DISPLAY, nên phải bỏ biến đó -> app con cũng mất nó.
      -- Vì vậy lưu lại vào ROFI_APPS_WAYLAND_DISPLAY, rofi-launch sẽ trả lại cho app.
      -- Xoá workaround này khi rofi fix preedit (thử: rofi -show drun trên Wayland).
      hl.bind(mod .. " + D", hl.dsp.exec_cmd([[ROFI_APPS_WAYLAND_DISPLAY="$WAYLAND_DISPLAY" env -u WAYLAND_DISPLAY XMODIFIERS=@im=none rofi -show drun -run-command "rofi-launch {cmd}"]]))
      hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("loginctl lock-session"))

      -- Print: chọn vùng, lưu vào ~/Pictures/Screenshots và copy vào clipboard
      hl.bind("Print", hl.dsp.exec_cmd(
        [[mkdir -p "$HOME/Pictures/Screenshots"; f="$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"; g=$(slurp) && grim -g "$g" "$f" && wl-copy < "$f"]]
      ))

      -- Shift+Print: chụp toàn màn hình
      hl.bind("SHIFT + Print", hl.dsp.exec_cmd(
        [[mkdir -p "$HOME/Pictures/Screenshots"; f="$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"; grim "$f" && wl-copy < "$f"]]
      ))

      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), { locked = true, repeating = true })
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), { locked = true, repeating = true })

      hl.bind(mod .. " + 1", hl.dsp.focus({ workspace = 1 }))
      hl.bind(mod .. " + 2", hl.dsp.focus({ workspace = 2 }))
      hl.bind(mod .. " + 3", hl.dsp.focus({ workspace = 3 }))
      hl.bind(mod .. " + 4", hl.dsp.focus({ workspace = 4 }))
      hl.bind(mod .. " + 5", hl.dsp.focus({ workspace = 5 }))

      hl.bind("ALT + Tab", hl.dsp.layout("focus r"))
      hl.bind("ALT + SHIFT + Tab", hl.dsp.layout("focus l"))
      hl.bind(mod .. " + J", hl.dsp.layout("move -col"))
      hl.bind(mod .. " + L", hl.dsp.layout("move +col"))

      hl.bind(mod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
      hl.bind(mod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
      hl.bind(mod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
      hl.bind(mod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
      hl.bind(mod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))

      hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
    '';
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general.disable_loading_bar = true;
      background = [
        {
          path = "screenshot";
          blur_passes = 2;
        }
      ];
      "input-field" = {
        monitor = "";
        size = "250, 60";
        outline_thickness = 2;
        dots_size = 0.2;
        dots_spacing = 0.2;
        dots_center = true;
        outer_color = "rgba(ffffff00)";
        inner_color = "rgba(00000080)";
        font_color = "rgba(ffffffff)";
        fade_on_empty = false;
        placeholder_text = "<i>Nhập mật khẩu...</i>";
        hide_input = false;
        rounding = -1;
        check_color = "rgba(00ff00aa)";
        fail_color = "rgba(ff0000aa)";
        capslock_color = "rgba(ffff00aa)";
        numlock_color = "rgba(ffff00aa)";
        bothlock_color = "rgba(ffff00aa)";
        invert_numlock = false;
        swap_font_color = false;
        position = "0, -120";
        halign = "center";
        valign = "center";
      };
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";   # mọi đường khóa đi qua đây, không mở trùng
        before_sleep_cmd = "loginctl lock-session";
      };
      listener = [
        { timeout = 300; on-timeout = "loginctl lock-session"; }
        {
          timeout = 600;
          # Giữ nguyên lệnh cũ. Nếu màn hình không tắt, thử cú pháp Lua:
          #   hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };

  systemd.user.services.hypridle.Install.WantedBy = lib.mkForce [ ];
}
