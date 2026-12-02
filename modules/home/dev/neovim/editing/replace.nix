{
  programs.nvf.settings.vim = {
    # Project-wide find and replace with a live preview.
    utility.grug-far-nvim.enable = true;

    keymaps = [
      {
        mode = "n";
        key = "<leader>fR";
        action = "<cmd>GrugFar<cr>";
        desc = "Find and replace [grug-far]";
      }
    ];
  };
}
