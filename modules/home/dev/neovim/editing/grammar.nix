{
  programs.nvf.settings.vim.lsp = {
    presets.harper.enable = true; # grammar checker
    # Spelling belongs to Neovim's spellcheck.
    servers.harper.settings.harper-ls.linters.SpellCheck = false;
  };
}
