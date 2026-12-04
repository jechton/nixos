# Browse undo history as a tree.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    utility.undotree.enable = true;
    keymaps = [
      (mkKeymap "n" "<leader>tu" "<cmd>UndotreeToggle<cr>" { desc = "Undo tree"; })
    ];
  };
}
