{
  programs.nvf.settings.vim = {
    languages.xml.enable = true;
    lsp.servers.lemminx.settings.xml = {
      # The server's formatter rearranges Android Studio's layout.
      format.enabled = false;
      # Android files have no schema to check against.
      validation.noGrammar = "ignore";
    };
  };
}
