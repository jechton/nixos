{
  programs.nvf.settings.vim = {
    # Side-by-side diffs of all changes, or of one file's history.
    utility.diffview-nvim.enable = true;

    keymaps = [
      {
        mode = "n";
        key = "<leader>gd";
        action = "<cmd>DiffviewOpen<cr>";
        desc = "Diff all changes [diffview]";
      }
      {
        mode = "n";
        key = "<leader>gh";
        action = "<cmd>DiffviewFileHistory %<cr>";
        desc = "File history [diffview]";
      }
      {
        mode = "n";
        key = "<leader>gq";
        action = "<cmd>DiffviewClose<cr>";
        desc = "Close diff [diffview]";
      }
    ];
  };
}
