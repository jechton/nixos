# Find and replace. <leader>fR is project-wide with a live preview. :S/old/new/g
# (vim-abolish) keeps case: talk, Talk and TALK become chat, Chat and CHAT.
{ mkKeymap, pkgs, ... }:
{
  programs.nvf.settings.vim = {
    utility.grug-far-nvim.enable = true;

    extraPlugins.vim-abolish.package = pkgs.vimPlugins.vim-abolish;

    keymaps = [
      (mkKeymap "n" "<leader>fR" "<cmd>GrugFar<cr>" { desc = "Find and replace [grug-far]"; })
    ];
  };
}
