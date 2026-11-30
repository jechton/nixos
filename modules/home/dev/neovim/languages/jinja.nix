{
  programs.nvf.settings.vim = {
    # The html module supplies the grammar for the HTML between template tags.
    languages.jinja.enable = true;

    # Nunjucks is close enough to Jinja to share its support.
    luaConfigRC.nunjucks = ''
      vim.filetype.add({ extension = { njk = "jinja", nunjucks = "jinja" } })
    '';
  };
}
