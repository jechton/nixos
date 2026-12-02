{
  # [x and ]x jump through buffers, indents, undo states, yanks, old files and
  # more. The comment and conflict targets are off: [c ]c belong to gitsigns
  # hunks, and git-conflict owns [x ]x.
  programs.nvf.settings.vim.mini.bracketed = {
    enable = true;
    setupOpts = {
      comment.suffix = "";
      conflict.suffix = "";
    };
  };
}
