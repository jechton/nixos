{ pkgs, ... }:
{
  # Ctrl-a / Ctrl-x also cycle words: true/false, yes/no, on/off, weekdays, months.
  programs.nvf.settings.vim.lazy.plugins."boole.nvim" = {
    package = pkgs.vimPlugins.boole-nvim;
    setupModule = "boole";
    setupOpts.mappings = {
      increment = "<C-a>";
      decrement = "<C-x>";
    };
  };
}
