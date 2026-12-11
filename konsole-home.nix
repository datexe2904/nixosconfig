{ ... }:

let
  fontFamily = "JetBrainsMono Nerd Font Mono";
  fontSize = 14;
in
{
  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        size = fontSize * 1.0;
        normal = {
          family = fontFamily;
          style = "Regular";
        };
        bold = {
          family = fontFamily;
          style = "Bold";
        };
        italic = {
          family = fontFamily;
          style = "Italic";
        };
        bold_italic = {
          family = fontFamily;
          style = "Bold Italic";
        };
      };

      colors = {
        primary = {
          background = "#1a1b26";
          foreground = "#a9b1d6";
        };
        normal = {
          black = "#32344a";
          red = "#f7768e";
          green = "#9ece6a";
          yellow = "#e0af68";
          blue = "#7aa2f7";
          magenta = "#ad8ee6";
          cyan = "#449dab";
          white = "#787c99";
        };
        bright = {
          black = "#444b6a";
          red = "#ff7a93";
          green = "#b9f27c";
          yellow = "#ff9e64";
          blue = "#6da6ff";
          magenta = "#bb9af7";
          cyan = "#0db9d7";
          white = "#acb0d0";
        };
      };

      window = {
        opacity = 0.85;
        blur = true;
        padding = {
          x = 10;
          y = 10;
        };
        dynamic_padding = true;
      };
    };
  };

  # ================= Foot =================
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "${fontFamily}:size=${toString fontSize}";
        pad = "10x10";
      };

      scrollback = {
        lines = 10000;
        multiplier = 3;
      };

      cursor = {
        blink = "yes";
      };

      "colors-dark" = {
        alpha = "0.85";
        foreground = "c0caf5";
        background = "1a1b26";

        regular0 = "15161E";
        regular1 = "f7768e";
        regular2 = "9ece6a";
        regular3 = "e0af68";
        regular4 = "7aa2f7";
        regular5 = "bb9af7";
        regular6 = "7dcfff";
        regular7 = "a9b1d6";

        bright0 = "414868";
        bright1 = "f7768e";
        bright2 = "9ece6a";
        bright3 = "e0af68";
        bright4 = "7aa2f7";
        bright5 = "bb9af7";
        bright6 = "7dcfff";
        bright7 = "c0caf5";

        dim0 = "ff9e64";
        dim1 = "db4b4b";
      };
    };
  };
}
