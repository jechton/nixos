{
  programs.nvf.settings.vim.languages.toml = {
    enable = true;
    lsp.servers = [ "tombi" ];
    extraDiagnostics.enable = false; # the tombi server already reports errors
  };
}
