{ pkgs, inputs, ... }:
let
  artcraft = inputs.artcraft.packages.${pkgs.stdenv.hostPlatform.system};
  # WordCraft 0.20.2 from source with a one-hunk patch: when "set left and first
  # indents with tabs" is enabled, Backspace must undo the whole-paragraph indent
  # Tab just added before it clears a manual first-line indent. Otherwise, on a
  # paragraph that already has a first-line indent (e.g. a 27pt report body), Tab
  # adds a left indent and Backspace wipes the original first-line indent instead.
  wordcraft =
    let
      version = "0.20.2";
      src = pkgs.fetchFromGitHub {
        owner = "storytold";
        repo = "wordcraft";
        tag = "v${version}";
        hash = "sha256-PqwRU/OWkIuonCTt8viE9OtkVBHwy7zgHF9c0FYWtJQ=";
      };
      # `harfbuzz-subset-sys` lives in a subdirectory of this repo and its
      # build.rs compiles ../../src, which cargo vendoring does not keep.
      harfbuzzSrc = pkgs.fetchFromGitHub {
        owner = "storytold";
        repo = "harfbuzz";
        rev = "f32ed1e548eaa8852bff47e49a90629a013a2faa";
        hash = "sha256-PlEbAy24wV10hgRVj5hNVA+x9f6nR6ltWKOPC2LTDZw=";
      };
      vendor = pkgs.rustPlatform.fetchCargoVendor {
        name = "wordcraft-${version}-vendor";
        inherit src;
        hash = "sha256-Ju87zmAIyHa6GgP5WjEXKUWtCWr5O2gsoa8kXHc4syg=";
      };
    in
    pkgs.wordcraft.overrideAttrs (old: {
      inherit version src;
      cargoDeps = pkgs.runCommandLocal "wordcraft-${version}-vendor-patched" { } ''
        cp -r ${vendor} $out
        chmod -R u+w $out
        # cargo vendoring of the `harfbuzz-subset-sys` git sub-crate drops the
        # repository's top-level src/ that its build.rs compiles from.
        cp -r ${harfbuzzSrc}/src $out/src
      '';
      patches = [
        ./wordcraft-backspace.patch
        ./wordcraft-firstline-tab.patch
        ./wordcraft-tab.patch
      ];
      postPatch = (old.postPatch or "") + ''
        # 0.20.2 has an unused `hayro` git patch whose package cargo vendor leaves out.
        sed -i -E '/^hayro = /d' Cargo.toml
      '';
    });
in
{
  imports = [
    ./chrome-home.nix
    ./shell.nix
    ./theme-home.nix
    ./konsole-home.nix
    ./mango.nix
  ];

  home.username = "datexe";
  home.homeDirectory = "/home/datexe";
  home.stateVersion = "26.05";
  home.overwriteBackup = true;
  home.enableNixpkgsReleaseCheck = false;
  # Fuzzel is wlroots-only (it needs wlr-layer-shell), which Mutter/GNOME does
  # not provide. Keep it for Niri/Mango, but under GNOME use the native
  # overview search as the launcher on Super+D.
  xdg.configFile."fuzzel/fuzzel.ini".text = ''
    [main]
    font=Iosevka Nerd Font:size=11
    width=26
    lines=10
    horizontal-pad=24
    vertical-pad=6
    inner-pad=4
  '';
  dconf.settings = {
    "org/gnome/shell/keybindings" = {
      toggle-overview = [ "<Super>d" ];
    };
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [ ];
    };
  };
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;
  xdg.configFile."niri/binds.kdl".source = ./niri/binds.kdl;

  # Notification daemon used by the Niri session (started from niri/config.kdl).
  xdg.configFile."mako/config".text = ''
    font=JetBrainsMono Nerd Font 11
    background-color=#101119ee
    text-color=#a9b1d6
    border-color=#7aa2f7
    border-size=2
    border-radius=12
    padding=12
    margin=10
    width=420
    max-visible=5
    default-timeout=6000
  '';

  # Power menu (Mod+X) in the Niri session.
  xdg.configFile."wlogout/layout".text = ''
    {
        "label" : "lock",
        "action" : "swaylock -f -c 101119",
        "text" : "Lock",
        "keybind" : "l"
    }
    {
        "label" : "hibernate",
        "action" : "systemctl hibernate",
        "text" : "Hibernate",
        "keybind" : "h"
    }
    {
        "label" : "logout",
        "action" : "niri msg action quit",
        "text" : "Logout",
        "keybind" : "e"
    }
    {
        "label" : "shutdown",
        "action" : "systemctl poweroff",
        "text" : "Shutdown",
        "keybind" : "s"
    }
    {
        "label" : "suspend",
        "action" : "systemctl suspend",
        "text" : "Suspend",
        "keybind" : "u"
    }
    {
        "label" : "reboot",
        "action" : "systemctl reboot",
        "text" : "Reboot",
        "keybind" : "r"
    }
  '';
  xdg.configFile."wlogout/style.css".text = ''
    * {
        font-family: "Iosevka Nerd Font", monospace;
        font-size: 16px;
        font-weight: bold;
    }
    window {
        background-color: rgba(16, 17, 25, 0.88);
    }
    button {
        color: #a9b1d6;
        background-color: #101119;
        border: 2px solid #32344a;
        border-radius: 18px;
        margin: 12px;
        padding: 24px;
    }
    button:hover, button:focus, button:active {
        background-color: #32344a;
        border-color: #7aa2f7;
        outline-style: none;
    }
  '';

  # Waybar config taken from Zeibytes/most-racist-rice-V2 (bar only).
  xdg.configFile."waybar/config.jsonc".source = ./waybar/config.jsonc;
  xdg.configFile."waybar/style.css".source = ./waybar/style.css;
  xdg.configFile."waybar/scripts/catloop.sh" = {
    source = ./waybar/scripts/catloop.sh;
    executable = true;
  };
  xdg.configFile."waybar/scripts/skull.sh" = {
    source = ./waybar/scripts/skull.sh;
    executable = true;
  };
  xdg.configFile."waybar/scripts/clipboard.sh" = {
    source = ./waybar/scripts/clipboard.sh;
    executable = true;
  };
  home.file.".local/share/fonts/Waycat.ttf".source = ./waybar/fonts/Waycat.ttf;

  home.packages = with pkgs; [
    spotify fastfetch gnome-tweaks 
    discord flatpak psmisc
    (onlyoffice-desktopeditors.override {
      extraFontPackages = with pkgs; [
        corefonts
        liberation_ttf
        dejavu_fonts
        noto-fonts
      ];
    })
    vlc cava cmatrix figlet htop btop
    qt6Packages.fcitx5-configtool hw-probe spotify-player
    file-roller
    tree gcc gnumake ncurses elfutils bison flex openssl perl
    waybar nerd-fonts.iosevka bc
    brightnessctl playerctl cliphist wl-clipboard
    swaybg swaylock mako wlogout pavucontrol
    artcraft.gridcraft
    artcraft.deckcraft
    wordcraft
	zotero
  ];
  programs.home-manager.enable = true;
}
