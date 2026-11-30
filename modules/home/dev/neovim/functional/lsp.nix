{
  programs.nvf.settings.vim.lsp = {
    enable = true;
    formatOnSave = true;
    lightbulb.enable = true; # marks lines with a code action
    trouble.enable = true; # list of errors and warnings, <leader>xq and others
    otter-nvim.enable = true; # LSP for code inside other files, <leader>lo
  };
}
