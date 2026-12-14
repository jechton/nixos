# Ctrl-s saves the file in normal mode.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim.keymaps = [
    (mkKeymap "n" "<C-s>" "<cmd>write<cr>" { desc = "Save"; })
  ];
}
