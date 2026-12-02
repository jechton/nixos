{
  programs.nvf.settings.vim.lsp = {
    enable = true;
    formatOnSave = true;
    inlayHints.enable = true; # inferred types and parameter names inline
    # Marks lines with a code action by coloring the line number, so it never
    # competes with diagnostic and git signs for the sign column.
    lightbulb = {
      enable = true;
      setupOpts = {
        sign.enabled = false;
        number.enabled = true;
      };
    };
    trouble.enable = true; # list of errors and warnings, <leader>xq and others
    otter-nvim.enable = true; # LSP for code inside other files, <leader>lo
    presets.tailwindcss-language-server.enable = true; # class completion, only in projects with a tailwind config
  };
}
