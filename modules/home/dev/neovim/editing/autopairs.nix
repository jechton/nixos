{
  # Closes brackets and quotes.
  programs.nvf.settings.vim.autopairs.nvim-autopairs = {
    enable = true;
    setupOpts.check_ts = true; # uses treesitter to skip strings and comments
  };
}
