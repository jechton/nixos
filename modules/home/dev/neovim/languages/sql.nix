{
  # The SQL dialect comes from a project's .sqruff file.
  programs.nvf.settings.vim.languages.sql = {
    enable = true;
    format.type = [ "sqruff" ];
    extraDiagnostics.types = [ "sqruff" ];
    lsp.enable = false; # sqls needs database connection settings
  };
}
