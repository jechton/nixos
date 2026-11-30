{
  # Open files as tabs. <leader>bmn and <leader>bmp reorder them.
  programs.nvf.settings.vim.tabline.nvimBufferline = {
    enable = true;
    mappings.closeCurrent = "<leader>bd"; # keeps splits open
  };
}
