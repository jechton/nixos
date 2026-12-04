# Indent width is read from each file (2 for new files). Tabs and trailing
# spaces are visible.
{
  programs.nvf.settings.vim = {
    # Width for new files.
    options = {
      list = true; # shows tabs, trailing spaces and non-breaking spaces
      shiftwidth = 2;
      tabstop = 2;
    };

    # Indent width read from each file. Guides are spaced by it.
    utility.guess-indent-nvim.enable = true;
  };
}
