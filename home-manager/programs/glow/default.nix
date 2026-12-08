{
  config,
  pkgs,
  lib,
  ...
}: let
  # Kanagawa Wave palette (rebelot/kanagawa.nvim)
  c = {
    fujiWhite = "#DCD7BA";
    oldWhite = "#C8C093";
    sumiInk3 = "#2A2A37";
    sumiInk4 = "#363646";
    sumiInk6 = "#54546D";
    fujiGray = "#727169";
    oniViolet = "#957FB8";
    springViolet2 = "#9CABCA";
    crystalBlue = "#7E9CD8";
    springBlue = "#7FB4CA";
    lightBlue = "#A3D4D5";
    waveAqua2 = "#7AA89F";
    springGreen = "#98BB6C";
    carpYellow = "#E6C384";
    boatYellow2 = "#C0A36E";
    surimiOrange = "#FFA066";
    sakuraPink = "#D27E99";
    waveRed = "#E46876";
    peachRed = "#FF5D62";
  };

  # glamour style, see https://github.com/charmbracelet/glamour/tree/master/styles
  style = {
    document = {
      block_prefix = "\n";
      block_suffix = "\n";
      color = c.fujiWhite;
      margin = 2;
    };
    block_quote = {
      color = c.fujiGray;
      italic = true;
      indent = 1;
      indent_token = "│ ";
    };
    paragraph = {};
    list = {level_indent = 2;};
    heading = {
      block_suffix = "\n";
      color = c.crystalBlue;
      bold = true;
    };
    h1 = {
      prefix = " ";
      suffix = " ";
      color = c.sumiInk3;
      background_color = c.oniViolet;
      bold = true;
    };
    h2 = {
      prefix = "## ";
      color = c.oniViolet;
    };
    h3 = {prefix = "### ";};
    h4 = {
      prefix = "#### ";
      color = c.springBlue;
    };
    h5 = {
      prefix = "##### ";
      color = c.waveAqua2;
    };
    h6 = {
      prefix = "###### ";
      color = c.fujiGray;
      bold = false;
    };
    text = {};
    strikethrough = {crossed_out = true;};
    emph = {
      italic = true;
      color = c.oldWhite;
    };
    strong = {
      bold = true;
      color = c.carpYellow;
    };
    hr = {
      color = c.sumiInk6;
      format = "\n────────\n";
    };
    item = {block_prefix = "• ";};
    enumeration = {block_prefix = ". ";};
    task = {
      ticked = "[✓] ";
      unticked = "[ ] ";
    };
    link = {
      color = c.springBlue;
      underline = true;
    };
    link_text = {
      color = c.lightBlue;
      bold = true;
    };
    image = {
      color = c.sakuraPink;
      underline = true;
    };
    image_text = {
      color = c.fujiGray;
      format = "Image: {{.text}} →";
    };
    code = {
      prefix = " ";
      suffix = " ";
      color = c.surimiOrange;
      background_color = c.sumiInk4;
    };
    code_block = {
      color = c.fujiWhite;
      margin = 2;
      chroma = {
        text.color = c.fujiWhite;
        error = {
          color = c.fujiWhite;
          background_color = c.waveRed;
        };
        comment = {
          color = c.fujiGray;
          italic = true;
        };
        comment_preproc.color = c.waveRed;
        keyword.color = c.oniViolet;
        keyword_reserved.color = c.oniViolet;
        keyword_namespace.color = c.sakuraPink;
        keyword_type.color = c.waveAqua2;
        operator.color = c.boatYellow2;
        punctuation.color = c.springViolet2;
        name.color = c.fujiWhite;
        name_builtin.color = c.peachRed;
        name_tag.color = c.oniViolet;
        name_attribute.color = c.carpYellow;
        name_class = {
          color = c.waveAqua2;
          bold = true;
        };
        name_constant.color = c.surimiOrange;
        name_decorator.color = c.boatYellow2;
        name_exception.color = c.waveRed;
        name_function.color = c.crystalBlue;
        name_other = {};
        literal = {};
        literal_number.color = c.sakuraPink;
        literal_date = {};
        literal_string.color = c.springGreen;
        literal_string_escape.color = c.boatYellow2;
        generic_deleted.color = c.waveRed;
        generic_emph.italic = true;
        generic_inserted.color = c.springGreen;
        generic_strong.bold = true;
        generic_subheading.color = c.fujiGray;
        background.background_color = c.sumiInk3;
      };
    };
    table = {};
    definition_list = {};
    definition_term = {};
    definition_description = {block_prefix = "\n🠶 ";};
    html_block = {};
    html_span = {};
  };

  # glow defaults to ~/Library/Preferences on macOS; pin it to XDG everywhere
  configDir = "${config.xdg.configHome}/glow";
in {
  home.packages = [pkgs.glow];
  home.sessionVariables.GLOW_CONFIG_HOME = configDir;

  xdg.configFile."glow/kanagawa.json".text = builtins.toJSON style;
  xdg.configFile."glow/glow.yml".text = lib.generators.toYAML {} {
    style = "${configDir}/kanagawa.json";
    width = 175;
  };
}
