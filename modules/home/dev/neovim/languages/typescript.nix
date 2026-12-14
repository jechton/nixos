{
  # Formatting and linting come from oxc.nix.
  programs.nvf.settings.vim.languages = {
    typescript = {
      enable = true;
      extraDiagnostics.enable = false;
    };
    tsx.enable = true;
  };
}
