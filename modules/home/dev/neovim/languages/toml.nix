{ lib, ... }:
{
  programs.nvf.settings.vim = {
    languages.toml = {
      enable = true;
      lsp.servers = [ "tombi" ];
      format.type = [ "tombi" ];
      extraDiagnostics.enable = false; # the tombi server already reports errors
    };

    # nvf passes --stdin-filepath, which tombi rejects.
    formatter.conform-nvim.setupOpts.formatters.tombi.args = lib.mkForce [
      "format"
      "--stdin-filename"
      "$FILENAME"
      "-"
    ];
  };
}
