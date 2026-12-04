# Project-wide find and replace with a live preview.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    utility.grug-far-nvim.enable = true;

    keymaps = [
      (mkKeymap "n" "<leader>fR" "<cmd>GrugFar<cr>" { desc = "Find and replace [grug-far]"; })
    ];
  };
}
