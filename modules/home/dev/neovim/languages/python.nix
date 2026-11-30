{
  programs.nvf.settings.vim = {
    languages.python = {
      enable = true;
      lsp.servers = [
        "basedpyright" # types
        "ruff" # lint rules from pyproject.toml
      ];
      format.type = [
        "ruff-fix"
        "ruff"
      ];
      extraDiagnostics.enable = false; # drops mypy, the servers cover it
      dap.enable = true;
    };

    # Matches plain pyright. The basedpyright default warns far more.
    lsp.servers.basedpyright.settings.basedpyright.analysis.typeCheckingMode = "standard";
  };
}
