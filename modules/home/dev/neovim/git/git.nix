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
      };
    };

    keymaps = [
      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>gy";
        action = ":GitLink<cr>"; # ":" passes a selection as the line range
        desc = "Copy git link to line";
      }
    ];
  };
}
