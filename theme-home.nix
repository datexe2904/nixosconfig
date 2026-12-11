{ pkgs, ... }:

let
  # Bibata chỉ có ảnh 16/20/22/24/28/32/40/... px, nên xin size 36 sẽ bị
  # fallback về 32. Thêm ảnh 36 px thật để GNOME render đúng 36.
  bibata-cursors-36 = pkgs.bibata-cursors.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      for f in configs/normal/x.build.toml configs/right/x.build.toml; do
        substituteInPlace "$f" \
          --replace-fail \
            'x11_sizes = [16, 20, 22, 24, 28, 32, 40, 48, 56, 64, 72, 80, 88, 96]' \
            'x11_sizes = [16, 20, 22, 24, 28, 32, 36, 40, 48, 56, 64, 72, 80, 88, 96]'
      done
    '';
  });
in
{
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = bibata-cursors-36;
    name = "Bibata-Modern-Classic";
    size = 36;
  };

  # GNOME Shell đọc key này. Giữ khớp với pointerCursor ở trên để shell,
  # GTK và Xwayland cùng ra 36 px.
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Bibata-Modern-Classic";
    cursor-size = 36;
  };

  # Chrome/Electron/Xwayland đọc env này thay vì gsettings.
  systemd.user.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "36";
  };

  # DMS/QuickShell uses the GTK3 platform theme for Qt icons. Without an
  # enabled/installed icon theme, Qt cannot find "fcitx-lotus" or standard icons.
  gtk = {
    enable = true;
    gtk3.iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    gtk4.iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };
}
