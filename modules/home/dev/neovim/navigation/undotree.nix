{
  programs.nvf.settings.vim = {
    # Browse undo history as a tree.
    utility.undotree.enable = true;
    keymaps = [
      {
        mode = "n";
        key = "<leader>tu";
        action = "<cmd>UndotreeToggle<cr>";
        desc = "Undo tree";
      }
    ];
  };
}
