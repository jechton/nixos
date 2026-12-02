{
  # Terminal tab title: "<project dir>: <file>", plus a mark when unsaved.
  # Updates as the directory or buffer changes. The terminal restores its own
  # title on exit.
  programs.nvf.settings.vim.options = {
    title = true;
    titlestring = "%{fnamemodify(getcwd(), ':t')}: %t%( %M%)";
  };
}
