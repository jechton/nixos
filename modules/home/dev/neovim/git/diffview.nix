# Side-by-side diffs of all changes, or of one file's history.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    utility.diffview-nvim.enable = true;

    keymaps = [
      (mkKeymap "n" "<leader>gd" "<cmd>DiffviewOpen<cr>" { desc = "Diff all changes [diffview]"; })
      (mkKeymap "n" "<leader>gh" "<cmd>DiffviewFileHistory %<cr>" { desc = "File history [diffview]"; })
      (mkKeymap "n" "<leader>gq" "<cmd>DiffviewClose<cr>" { desc = "Close diff [diffview]"; })
    ];
  };
}
