{ config, lib, pkgs, ... }:

let
  screenshot = pkgs.writeShellScriptBin "mango-screenshot" ''
    set -eu
    mode="''${1:-area}"
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%F_%H-%M-%S).png"

    case "$mode" in
      area)
        geometry="$(${pkgs.slurp}/bin/slurp)"
        ${pkgs.grim}/bin/grim -g "$geometry" "$file"
        ;;
      screen)
        ${pkgs.grim}/bin/grim "$file"
        ;;
      *)
        echo "usage: mango-screenshot area|screen" >&2
        exit 1
        ;;
    esac

    ${pkgs.wl-clipboard}/bin/wl-copy < "$file"
  '';
  dmsMedia = pkgs.writeShellScriptBin "mango-dms-media" ''
    set -eu
    dms="${pkgs.dux-shell}/bin/dms"
    case "''${1:-}" in
      vol-up)      "$dms" ipc call audio increment 5% ;;
      vol-down)    "$dms" ipc call audio decrement 5% ;;
      vol-mute)    "$dms" ipc call audio mute ;;
      bright-up)   "$dms" ipc call brightness increment 5 "" ;;
      bright-down) "$dms" ipc call brightness decrement 5 "" ;;
      *)
        echo "usage: mango-dms-media vol-up|vol-down|vol-mute|bright-up|bright-down" >&2
        exit 1
        ;;
    esac
  '';
in
{
  home.packages = with pkgs; [
    grim
    slurp
    wlr-randr
    wl-clipboard
    screenshot
    dmsMedia
  ];
  services.polkit-gnome.enable = false;

  systemd.user.targets.mango-session = {
    Unit = {
      Description = "mango compositor session";
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };

  xdg.configFile = {
    "mango/config.conf".text = ''
      env=XCURSOR_THEME,Bibata-Modern-Ice
      env=XCURSOR_SIZE,32
      env=XMODIFIERS,@im=fcitx
      env=QT_IM_MODULES,wayland;fcitx

      exec_once=${pkgs.dbus}/bin/dbus-update-activation-environment --systemd --all
      # Use the system wrapper so Lotus/addons are on FCITX_ADDON_DIRS.
      exec_once=/run/current-system/sw/bin/fcitx5
      exec_once=${pkgs.systemd}/bin/systemctl --user start mango-session.target

      blur=1
      blur_layer=1
      blur_optimized=1
      blur_params_num_passes = 2
      blur_params_radius = 4
      blur_params_noise = 0.02
      blur_params_brightness = 0.9
      blur_params_contrast = 0.9
      blur_params_saturation = 1.1

      shadows = 0
      layer_shadows = 0
      shadow_only_floating = 1
      shadows_size = 10
      shadows_blur = 15
      shadows_position_x = 0
      shadows_position_y = 0
      shadows_color= 0x000000ff

      border_radius=8
      no_radius_when_single=0
      focused_opacity=1.0
      unfocused_opacity=1.0

      dim_enable=0
      dim_focused_color=0x00000000
      dim_unfocused_color=0x00000055

      animations=1
      layer_animations=1
      animation_type_open=slide
      animation_type_close=slide
      animation_fade_in=1
      animation_fade_out=1
      tag_animation_direction=1
      zoom_initial_ratio=0.4
      zoom_end_ratio=0.8
      fade_in_begin_opacity=0.5
      fade_out_begin_opacity=0.8
      animation_duration_move=500
      animation_duration_open=400
      animation_duration_tag=350
      animation_duration_close=800
      animation_duration_focus=0
      animation_curve_open=0.46,1.0,0.29,1
      animation_curve_move=0.46,1.0,0.29,1
      animation_curve_tag=0.46,1.0,0.29,1
      animation_curve_close=0.08,0.92,0,1
      animation_curve_focus=0.46,1.0,0.29,1
      animation_curve_opacity_fade_out=0.5,0.5,0.5,0.5
      animation_curve_opacity_fade_in=0.46,1.0,0.29,1
      scroller_structs=4
      scroller_default_proportion=0.5
      scroller_focus_center=1
      scroller_prefer_center=1
      edge_scroller_pointer_focus=1
      edge_scroller_focus_allow_speed=0.0
      scroller_ignore_proportion_single=1
      scroller_default_proportion_single=1.0
      scroller_proportion_preset=0.5,1.0

      new_is_master=1
      default_master_factor=0.55
      default_master_count=1
      tag_num=9
      tag_gather=1
      smart_gaps=0
      dwindle_smart_split=0
      dwindle_drop_simple_split=1
      dwindle_manual_split=0
      dwindle_horizontal_split=1
      dwindle_vertical_split=1
      dwindle_preserve_split=0
      monocle_tab_mode=1
      monocle_no_border=0
      monocle_no_gap=0
      monocle_no_radius=0
      deck_tab_mode=1
      hotarea_size=10
      enable_hotarea=0
      hotarea_disable_on_fullscreen=1
      overview_gap_inner=5
      overview_gap_outer=30
      overcircle_center_ratio=0.5
      title_message_bar_height=52
      title_message_bar_gap=20
      no_border_when_single=0
      axis_bind_apply_timeout=100
      focus_on_activate=1
      idle_inhibit_ignore_visible=0
      idle_inhibit_when_fullscreen=0
      sloppy_focus=0
      warp_cursor=1
      focus_cross_monitor=0
      focus_direction_only_zone_overlap=1
      focus_cross_tag=0
      enable_floating_snap=0
      snap_distance=30
      float_full_to_top=0
      cursor_size=32
      drag_tile_to_tile=1
      repeat_rate=25
      repeat_delay=600
      numlock_on=0
      xkb_rules_layout=us
      disable_trackpad=0
      tap_to_click=1
      tap_and_drag=1
      drag_lock=1
      trackpad_natural_scrolling=1
      trackpad_disable_while_typing=1
      trackpad_left_handed=0
      trackpad_middle_button_emulation=0
      swipe_min_threshold=1
      mouse_natural_scrolling=0
      gap_inner_horizontal=8
      gap_inner_vertical=8
      gap_outer_horizontal=0
      gap_outer_vertical=8
      scratchpad_width_ratio=0.8
      scratchpad_height_ratio=0.9
      border_px=2
      root_color=0x201b14ff
      border_color=0x444444ff
      drop_color=0x8FBA7C55
      split_color=0xEB441EFF
      focus_color=0xc9b890ff
      maximized_screen_color=0x89aa61ff
      urgent_color=0xad401fff
      scratchpad_color=0x516c93ff
      global_color=0xb153a7ff
      overlay_color=0x14a57cff
      tag_rule=id:1,layout_name:scroller
      tag_rule=id:2,layout_name:scroller
      tag_rule=id:3,layout_name:scroller
      tag_rule=id:4,layout_name:scroller
      tag_rule=id:5,layout_name:scroller
      tag_rule=id:6,layout_name:scroller
      tag_rule=id:7,layout_name:scroller
      tag_rule=id:8,layout_name:scroller
      tag_rule=id:9,layout_name:scroller
      circle_layout=scroller
      bind=SUPER,r,reload_config
      bind=Alt,space,spawn,fuzzel
      bind=SUPER,Return,spawn,foot
      binds=SUPER+SHIFT,XF86Assistant,spawn,foot

      bind=SUPER,space,spawn,${pkgs.dux-shell}/bin/dms ipc call launcher toggle
      bind=SUPER,s,spawn,${pkgs.dux-shell}/bin/dms ipc call control-center toggle
      bind=SUPER+SHIFT,l,spawn,${pkgs.dux-shell}/bin/dms ipc call lock lock

      # exit / close
      bind=SUPER,Escape,quit
      bind=SUPER+SHIFT,Escape,quit
      bind=SUPER,q,killclient

      # focus
      bind=SUPER,Tab,focusstack,next
      bind=SUPER+SHIFT,Tab,focusstack,prev
      bind=ALT,Tab,focusstack,next
      bind=ALT+SHIFT,Tab,focusstack,prev
      bind=ALT,Left,focusdir,left
      bind=ALT,Right,focusdir,right
      bind=ALT,Up,focusdir,up
      bind=ALT,Down,focusdir,down
      bind=SUPER,Left,focusdir,left
      bind=SUPER,Right,focusdir,right
      bind=SUPER,Up,focusdir,up
      bind=SUPER,Down,focusdir,down

      # move window
      bind=SUPER+SHIFT,Up,move_client,up
      bind=SUPER+SHIFT,Down,move_client,down
      bind=SUPER+SHIFT,Left,move_client,left
      bind=SUPER+SHIFT,Right,move_client,right
      bind=SUPER,J,scroller_stack,left
      bind=SUPER,L,scroller_stack,right

      # window status
      bind=SUPER+ALT,g,toggleglobal,
      bind=SUPER+ALT,Left,focusstack,prev
      bind=SUPER+ALT,Right,focusstack,next
      bind=ALT,backslash,togglefloating,
      bind=SUPER,V,togglefloating
      bind=SUPER,M,togglemaximizescreen,
      bind=SUPER,F,switch_proportion_preset,
      bind=ALT,f,togglefullscreen,
      bind=ALT+SHIFT,f,togglefakefullscreen,
      bind=SUPER,i,minimized,
      bind=SUPER,O,toggleoverview
      bind=SUPER+SHIFT,I,restore_minimized
      bind=ALT,z,toggle_scratchpad

      # scroller
      bind=ALT,e,set_proportion,1.0
      bind=ALT,x,switch_proportion_preset,
      bind=alt+super+ctrl,Left,scroller_stack,left
      bind=alt+super+ctrl,Right,scroller_stack,right
      bind=alt+super+ctrl,Up,scroller_stack,up
      bind=alt+super+ctrl,Down,scroller_stack,down

      # tags / workspace
      bind=CTRL,Left,viewtoleft_have_client,0
      bind=CTRL,Right,viewtoright_have_client,0
      bind=CTRL+SUPER,Left,tagmon,left
      bind=CTRL+SUPER,Right,tagmon,right
      bind=CTRL+SUPER,1,view,1,0
      bind=CTRL+SUPER,2,view,2,0
      bind=CTRL+SUPER,3,view,3,0
      bind=CTRL+SUPER,4,view,4,0
      bind=CTRL+SUPER,5,view,5,0
      bind=CTRL+SUPER,6,view,6,0
      bind=CTRL+SUPER,7,view,7,0
      bind=CTRL+SUPER,8,view,8,0
      bind=CTRL+SUPER,9,view,9,0
      bind=SUPER,1,view,1,0
      bind=SUPER,2,view,2,0
      bind=SUPER,3,view,3,0
      bind=SUPER,4,view,4,0
      bind=SUPER,5,view,5,0
      bind=SUPER+SHIFT,1,tag,1,0
      bind=SUPER+SHIFT,2,tag,2,0
      bind=SUPER+SHIFT,3,tag,3,0
      bind=SUPER+SHIFT,4,tag,4,0
      bind=SUPER+SHIFT,5,tag,5,0

      # monitor
      bind=alt+shift,Left,focusmon,left
      bind=alt+shift,Right,focusmon,right

      # gaps
      bind=ALT+SHIFT,X,incgaps,1
      bind=ALT+SHIFT,Z,incgaps,-1
      bind=ALT+SHIFT,R,togglegaps

      # movewin / resizewin
      bind=CTRL+SHIFT,Up,movewin,+0,-50
      bind=CTRL+SHIFT,Down,movewin,+0,+50
      bind=CTRL+SHIFT,Left,movewin,-50,+0
      bind=CTRL+SHIFT,Right,movewin,+50,+0
      bind=CTRL+ALT,Up,resizewin,+0,-50
      bind=CTRL+ALT,Down,resizewin,+0,+50
      bind=CTRL+ALT,Left,resizewin,-50,+0
      bind=CTRL+ALT,Right,resizewin,+50,+0

      # launcher
      bind=SUPER,D,spawn,fuzzel

      bind=NONE,Print,spawn,${screenshot}/bin/mango-screenshot area
      bind=SHIFT,Print,spawn,${screenshot}/bin/mango-screenshot screen

      bindl=NONE,XF86AudioRaiseVolume,spawn,${dmsMedia}/bin/mango-dms-media vol-up
      bindl=NONE,XF86AudioLowerVolume,spawn,${dmsMedia}/bin/mango-dms-media vol-down
      bindl=NONE,XF86AudioMute,spawn,${dmsMedia}/bin/mango-dms-media vol-mute
      bindl=NONE,XF86MonBrightnessUp,spawn,${dmsMedia}/bin/mango-dms-media bright-up
      bindl=NONE,XF86MonBrightnessDown,spawn,${dmsMedia}/bin/mango-dms-media bright-down

      mousebind=SUPER,btn_left,moveresize,curmove
      mousebind=NONE,btn_middle,togglemaximizescreen,0
      mousebind=SUPER,btn_right,moveresize,curresize
      axisbind=SUPER,UP,viewtoleft_have_client
      axisbind=SUPER,DOWN,viewtoright_have_client
      gesturebind=none,left,3,focusdir,left
      gesturebind=none,right,3,focusdir,right
      gesturebind=none,up,3,focusdir,up
      gesturebind=none,down,3,focusdir,down
      gesturebind=none,right,4,viewprev_have_client
      gesturebind=none,left,4,viewnext_have_client
      gesturebind=none,up,4,enteroverview
      gesturebind=none,down,4,leaveoverview

      layer_rule=animation_type_open:zoom,layer_name:launcher
      layer_rule=animation_type_close:zoom,layer_name:launcher
      layer_rule=layer_name:selection,no_blur:1

      window_rule=app_id:^google-chrome$,scroller_proportion:1.0,scroller_proportion_single:1.0

      source=${config.home.homeDirectory}/.config/mango/dms/outputs.conf
      source=${config.home.homeDirectory}/.config/mango/dms/windowrules.conf

      monitor_rule=name:^eDP-1$,width:1920,height:1200,refresh:60,x:0,y:0,scale:1,primary:1
      monitor_rule=name:^HDMI-A-1$,width:1920,height:1080,refresh:60,x:0,y:0,scale:1

      allow_shortcuts_inhibit=0
    '';

  };

  home.activation.copyDmsBaseline =
    let
      baseline = {
        "colors.conf" = ./dms/colors.conf;
        "cursor.conf" = ./dms/cursor.conf;
        "input.conf" = ./dms/input.conf;
        "layout.conf" = ./dms/layout.conf;
        "outputs.conf" = ./dms/outputs.conf;
        "windowrules.conf" = ./dms/windowrules.conf;
      };
    in
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      dmsDir="$HOME/.config/mango/dms"
      mkdir -p "$dmsDir"

      for name in colors.conf cursor.conf input.conf layout.conf outputs.conf windowrules.conf; do
        if [ -L "$dmsDir/$name" ]; then
          rm -f "$dmsDir/$name"
        fi
      done

      ${lib.concatStringsSep "\n" (lib.mapAttrsToList
        (name: path: ''
          if [ ! -e "$dmsDir/${name}" ]; then
            cp ${path} "$dmsDir/${name}"
          fi
          chmod u+w "$dmsDir/${name}"
        '')
        baseline)}

      [ -e "$dmsDir/binds.conf" ] || : > "$dmsDir/binds.conf"
      [ -e "$dmsDir/outputs.conf" ] || : > "$dmsDir/outputs.conf"
    '';

  services.swayidle = {
    enable = true;
    systemdTargets = [ "mango-session.target" ];
    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.dux-shell}/bin/dms ipc call lock lock";
      }
      {
        timeout = 600;
        command = "${pkgs.dux-shell}/bin/dms dpms off";
        resumeCommand = "${pkgs.dux-shell}/bin/dms dpms on";
      }
    ];
    events = {
      before-sleep = "${pkgs.dux-shell}/bin/dms ipc call lock lock";
    };
  };
}
