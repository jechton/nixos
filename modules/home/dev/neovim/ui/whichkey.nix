{
  # Popup listing the keys that can follow the ones typed so far.
  programs.nvf.settings.vim.binds.whichKey = {
    enable = true;

    # Names for the key groups.
    register = {
      "<leader><leader>" = "Swap buffers";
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
      "<leader>q" = "Session";
      "<leader>t" = "Toggle / Todo";
      "<leader>td" = "Todo";
      "<leader>x" = "Trouble";
      "g#" = "Search word backward (any match)";
      "g&" = "Repeat last :s on all lines";
      "g*" = "Search word forward (any match)";
      "g+" = "Newer text state";
      "g-" = "Older text state";
      "g8" = "Show UTF-8 bytes";
      "g?" = "Rot13";
      "g@" = "Run operatorfunc";
      "gE" = "End of previous WORD";
      "gF" = "Open file at line";
      "gI" = "Insert at column 1";
      "gJ" = "Join without spaces";
      "gM" = "Middle of text line";
      "gS" = "Split or join arguments";
      "gP" = "Paste before, cursor after";
      "gQ" = "Ex mode";
      "g`" = "Go to mark exactly (keep jumplist)";
      "ga" = "Show character code";
      "gh" = "Select mode";
      "gj" = "Down one screen line";
      "gk" = "Up one screen line";
      "gm" = "Middle of screen line";
      "go" = "Go to byte offset";
      "gp" = "Paste after, cursor after";
      "gq" = "Format lines";
      "gO" = "Document symbols";
      "gr" = "LSP";
      "gra" = "Code action";
      "gri" = "Implementation";
      "grn" = "Rename";
      "grr" = "References";
      "grt" = "Type definition";
      "grx" = "Run code lens";
      "gz" = "Surround";
      "gzd" = "Delete surround";
      "gzr" = "Change surround";
      "gzz" = "Surround line";
      "gZ" = "Surround on new lines";
      "gZR" = "Change surround on new lines";
      "gZZ" = "Surround line on new lines";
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
      ];
    };
  };
}
