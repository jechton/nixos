# Left column with fold markers, signs and relative line numbers. Length limit
# line from .editorconfig.
{ config, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
in
{
  programs.nvf.settings.vim = {
    options = {
      # Line just past the length limit, in projects whose .editorconfig sets one.
      colorcolumn = "+1";

      # One sign per line, to keep the gutter narrow. The highest priority wins.
      signcolumn = "yes:1";

      # Cursor hold fires after this many ms, which is when the lightbulb updates.
      updatetime = 100;

      # Fold markers in a column left of the signs. fillchars picks the glyphs.
      foldcolumn = "1";
    };

    # Dim relative numbers, bright bold current line.
    highlight = {
      LineNr.fg = colors.base03;
      CursorLineNr = {
        fg = colors.base0D;
        bold = true;
      };
    };
  };
}
