# <leader>m flips a list or map between one line and block form. Handles YAML
# lists, which gS can't.
{ pkgs, ... }:
{
  # mini.splitjoin can't do YAML `[a, b]` <-> `- a` lists, treesj can.
  programs.nvf.settings.vim = {
    lazy.plugins."treesj" = {
      package = pkgs.vimPlugins.treesj;
      setupModule = "treesj";
      setupOpts.use_default_keymaps = false;
      keys = [
        {
          mode = "n";
          key = "<leader>m";
          action = "<cmd>TSJToggle<cr>";
          desc = "Toggle list or map layout";
        }
      ];
    };
  };
}
