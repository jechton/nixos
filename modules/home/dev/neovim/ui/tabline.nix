{
  # Open files as tabs. <leader>bmn and <leader>bmp reorder them.
  programs.nvf.settings.vim.tabline.nvimBufferline = {
    enable = true;
    mappings.closeCurrent = "<leader>bd"; # keeps splits open
    setupOpts.options = {
      numbers = "none";
      separator_style = "thin"; # square, a thin line between tabs
      diagnostics = "nvim_lsp";
      indicator = {
        icon = "▎";
        style = "icon";
      };
      show_buffer_close_icons = false;
      show_close_icon = false;
      move_wraps_at_ends = true;
      sort_by = "insert_after_current"; # new buffers open next to the current one
      # Sidebars the tabs shift over. Setting the list replaces nvf's default,
      # so neo-tree is repeated here.
      offsets = [
        {
          filetype = "neo-tree";
          text = "File Explorer";
          highlight = "Directory";
          separator = true;
        }
        {
          filetype = "undotree";
          text = "Undo Tree";
          highlight = "Directory";
          separator = true;
        }
      ];
    };
  };
}
