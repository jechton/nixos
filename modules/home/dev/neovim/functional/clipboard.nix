{
  # Yank, delete and paste use the Wayland system clipboard.
  programs.nvf.settings.vim.clipboard = {
    enable = true;
    registers = "unnamedplus";
    providers.wl-copy.enable = true;
  };
}
