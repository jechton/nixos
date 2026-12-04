# [ and ] followed by a letter jump through buffers, indents, undo states,
# yanks, old files and more.
{
  # The comment and conflict targets are off: [c ]c belong to gitsigns
  # hunks, and git-conflict owns [x ]x.
  programs.nvf.settings.vim.mini.bracketed = {
    enable = true;
    setupOpts = {
      comment.suffix = "";
      conflict.suffix = "";
      # ]d and [d jump without a float: the message is already on the line.
      diagnostic.options.float = false;
    };
  };
}
