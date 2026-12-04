# Huge or minified files (over 1.5 MB, or very long lines) open with the heavy
# features off.
{
  # Such files get the filetype "bigfile". Language servers, treesitter, linters
  # and formatters key off the filetype, so none of them attach. A long line is
  # 1000 bytes on average.
  programs.nvf.settings.vim = {
    utility.snacks-nvim = {
      enable = true;
      setupOpts.bigfile.enabled = true;
    };

    spellcheck.ignoredFiletypes = [ "bigfile" ];
    visuals.indent-blankline.setupOpts.exclude.filetypes = [ "bigfile" ];
    # Setting the list replaces nvf's default, so its entries are repeated.
    ui.illuminate.setupOpts.filetypes_denylist = [
      "NvimTree"
      "TelescopePrompt"
      "bigfile"
      "dirvish"
      "fugitive"
      "help"
      "neo-tree"
      "notify"
    ];
  };
}
