{
  programs.nvf.settings.vim = {
    languages.yaml.enable = true;

    # nvim-treesitter's indentexpr reads a syntax tree that is stale while gq
    # splits a line, so wrapped block scalar lines lose their indent. Excluding
    # YAML keeps Neovim's own indenter, which reads the buffer text.
    treesitter.indent.excludes = [ "yaml" ];
  };
}
