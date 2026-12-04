# Ctrl+hjkl moves between splits, Ctrl+arrows resizes them.
{
  programs.nvf.settings.vim = {
    # New splits open below and to the right of the current window.
    options = {
      splitbelow = true;
      splitright = true;
    };

    utility.smart-splits = {
      enable = true;
      keymaps = {
        resize_left = "<C-Left>";
        resize_down = "<C-Down>";
        resize_up = "<C-Up>";
        resize_right = "<C-Right>";
      };
    };
  };
}
