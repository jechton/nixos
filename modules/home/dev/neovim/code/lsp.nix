{
  programs.nvf.settings.vim.lsp = {
    enable = true;
    formatOnSave = true;
    inlayHints.enable = true; # inferred types and parameter names inline
    lightbulb.enable = true; # marks lines with a code action
    trouble.enable = true; # list of errors and warnings, <leader>xq and others
    otter-nvim.enable = true; # LSP for code inside other files, <leader>lo
    presets.tailwindcss-language-server.enable = true; # class completion, only in projects with a tailwind config
  };
}
