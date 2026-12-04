# Closes brackets and quotes. Enter between an opening and closing tag puts the
# cursor on its own line between them.
{
  programs.nvf.settings.vim = {
    autopairs.nvim-autopairs = {
      enable = true;
      setupOpts.check_ts = true; # uses treesitter to skip strings and comments
    };

    # Runs once the plugin loads, on first insert.
    lazy.plugins.nvim-autopairs.after = ''
      require("nvim-autopairs").add_rule(require("nvim-autopairs.rule")(">", "</"):only_cr())
    '';
  };
}
