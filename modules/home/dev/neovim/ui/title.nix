# The terminal tab title shows the project folder and file, with a mark when
# unsaved.
{
  # "<project dir>: <file>". The terminal restores its own title on exit.
  programs.nvf.settings.vim.options = {
    title = true;
    titlestring = "%{fnamemodify(getcwd(), ':t')}: %t%( %M%)";
  };
}
