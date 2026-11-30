{
  # Popup listing the keys that can follow the ones typed so far.
  programs.nvf.settings.vim.binds.whichKey = {
    enable = true;

    # Names for the key groups.
    register = {
      "<leader>b" = "Buffers";
      "<leader>bm" = "Move";
      "<leader>bs" = "Sort";
      "<leader>bsi" = "Sort buffers by ID";
      "<leader>c" = "Conflicts";
      "<leader>d" = "Debug";
      "<leader>dg" = "Step";
      "<leader>dv" = "Stack";
      "<leader>f" = "Find";
      "<leader>fl" = "LSP";
      "<leader>fls" = "Symbols";
      "<leader>fv" = "Git";
      "<leader>g" = "Git";
      "<leader>h" = "Git hunks";
      "<leader>l" = "LSP";
      "<leader>lg" = "Go to";
      "<leader>lt" = "Toggle";
      "<leader>lw" = "Workspace";
      "<leader>t" = "Toggle / Todo";
      "<leader>td" = "Todo";
      "<leader>x" = "Trouble";
      "gz" = "Surround";
      "gZ" = "Surround on new lines";
    };

    setupOpts = {
      preset = "modern";
      win.border = "rounded";

      # Icons for entries the built-in rules miss. Patterns match the
      # lowercased description.
      icons.rules = [
        {
          pattern = "^conflicts$";
          icon = " ";
          color = "orange";
        }
        {
          pattern = "^lsp$";
          icon = " ";
          color = "azure";
        }
        {
          pattern = "^nix$";
          icon = " ";
          color = "blue";
        }
        {
          pattern = "^trouble$";
          icon = " ";
          color = "red";
        }
        {
          pattern = "%[trouble%]";
          icon = " ";
          color = "red";
        }
        {
          pattern = "%[otter";
          icon = " ";
          color = "azure";
        }
        {
          pattern = "^go to$";
          icon = " ";
          color = "azure";
        }
        {
          pattern = "^workspace$";
          icon = " ";
          color = "azure";
        }
        {
          pattern = "^surround";
          icon = " ";
          color = "purple";
        }
        {
          pattern = "^align";
          icon = " ";
          color = "purple";
        }
        {
          pattern = "cheatsheet";
          icon = " ";
          color = "yellow";
        }
      ];
    };
  };
}
