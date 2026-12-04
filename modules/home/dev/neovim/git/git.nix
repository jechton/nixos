# Git signs beside changed lines, hunk actions, conflict resolution, and copying
# a link to a line.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    git = {
      # Includes gitsigns, fugitive, git-conflict, gitlinker and hunk.
      enable = true;
      gitsigns = {
        # Its code actions print a debug message.
        codeActions.enable = false;
        # The default, <leader>td, delays the todo-comments <leader>tdq keys.
        mappings.toggleDeleted = "<leader>tD";
        # One thin bar for every kind of change, told apart by color, as in
        # AstroNvim. The default deletion mark reads as a stray underscore.
        setupOpts =
          let
            bar = {
              text = "▎";
            };
            signs = {
              add = bar;
              change = bar;
              delete = bar;
              topdelete = bar;
              changedelete = bar;
              untracked = bar;
            };
          in
          {
            inherit signs;
            signs_staged = signs;
          };
      };
    };

    keymaps = [
      # ":" passes a selection as the line range.
      (mkKeymap [ "n" "x" ] "<leader>gy" ":GitLink<cr>" { desc = "Copy git link to line"; })
    ];
  };
}
