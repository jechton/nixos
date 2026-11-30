{ config, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
in
{
  programs.nvf.settings.vim = {
    # Width for new files.
    options = {
      shiftwidth = 2;
      tabstop = 2;
    };

    # Indent width read from each file. Guides are spaced by it.
    utility.guess-indent-nvim.enable = true;

    # Theme colors for the rainbow brackets.
    highlight = {
      RainbowDelimiterRed.fg = colors.base08;
      RainbowDelimiterYellow.fg = colors.base0A;
      RainbowDelimiterBlue.fg = colors.base0D;
      RainbowDelimiterOrange.fg = colors.base09;
      RainbowDelimiterGreen.fg = colors.base0B;
      RainbowDelimiterViolet.fg = colors.base0E;
      RainbowDelimiterCyan.fg = colors.base0C;
    };

    # Brackets colored by depth.
    visuals.rainbow-delimiters.enable = true;

    # Plain indent guides. The current block's guide takes its bracket color.
    visuals.indent-blankline = {
      enable = true;
      setupOpts.scope = {
        highlight = [
          "RainbowDelimiterRed"
          "RainbowDelimiterYellow"
          "RainbowDelimiterBlue"
          "RainbowDelimiterOrange"
          "RainbowDelimiterGreen"
          "RainbowDelimiterViolet"
          "RainbowDelimiterCyan"
        ];
        # Guide only, no underlines on the first and last line.
        show_start = false;
        show_end = false;
        # Bracketed blocks count as scopes. Add node types per language.
        include.node_type.nix = [
          "attrset_expression"
          "list_expression"
          "parenthesized_expression"
          "rec_attrset_expression"
        ];
      };
    };

    # Picks the scope color from the bracket that opens it.
    luaConfigPost = ''
      local ibl_hooks = require("ibl.hooks")
      ibl_hooks.register(ibl_hooks.type.SCOPE_HIGHLIGHT, ibl_hooks.builtin.scope_highlight_from_extmark)
    '';
  };
}
