# Rainbow brackets, and indent guides with the current block highlighted.
{ config, lib, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
  # Rainbow bracket colors, outermost first.
  rainbow = [
    {
      name = "Red";
      color = colors.base08;
    }
    {
      name = "Yellow";
      color = colors.base0A;
    }
    {
      name = "Blue";
      color = colors.base0D;
    }
    {
      name = "Orange";
      color = colors.base09;
    }
    {
      name = "Green";
      color = colors.base0B;
    }
    {
      name = "Violet";
      color = colors.base0E;
    }
    {
      name = "Cyan";
      color = colors.base0C;
    }
  ];
  group = name: "RainbowDelimiter${name}";
in
{
  programs.nvf.settings.vim = {
    # Theme colors for the rainbow brackets.
    highlight = lib.listToAttrs (map (r: lib.nameValuePair (group r.name) { fg = r.color; }) rainbow);

    # Brackets colored by depth.
    visuals.rainbow-delimiters.enable = true;

    # Plain indent guides. The current block's guide takes its bracket color.
    visuals.indent-blankline = {
      enable = true;
      setupOpts.scope = {
        highlight = map (r: group r.name) rainbow;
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
