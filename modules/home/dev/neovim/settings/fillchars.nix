# Fold arrows in the left column, and no ~ markers after the last line.
{
  programs.nvf.settings.vim.options.fillchars = builtins.concatStringsSep "," [
    "eob: " # hide the ~ markers after the last line
    # Fold column: arrows where a fold starts, blank elsewhere.
    "foldclose:▸"
    "foldinner: " # replaces the nesting depth digits
    "foldopen:▾"
    "foldsep: "
  ];
}
