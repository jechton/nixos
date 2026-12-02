{
  programs.nvf.settings.vim.options.fillchars = builtins.concatStringsSep "," [
    "eob: " # hide the ~ markers after the last line
  ];
}
