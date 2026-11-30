{ lib, ... }:
{
  programs.nvf.settings.vim.autocomplete.blink-cmp = {
    enable = true;
    # Premade snippet collection for the snippets source.
    friendly-snippets.enable = true;
    # Emoji completion after ":", alongside the default sources.
    sourcePlugins.emoji.enable = true;
    setupOpts = {
      # Nothing is selected or typed into the file until picked.
      completion.list.selection = {
        preselect = false;
        auto_insert = false;
      };
      # Tab moves between snippet fields even with the menu open.
      # Ctrl-j, Ctrl-k and the arrows pick from the menu, inside snippets too.
      keymap = {
        "<Tab>" = lib.mkForce [
          "snippet_forward"
          "select_next"
          "fallback"
        ];
        "<S-Tab>" = lib.mkForce [
          "snippet_backward"
          "select_prev"
          "fallback"
        ];
        "<C-j>" = [
          "select_next"
          "fallback"
        ];
        "<C-k>" = [
          "select_prev"
          "fallback"
        ];
        "<Down>" = [
          "select_next"
          "fallback"
        ];
        "<Up>" = [
          "select_prev"
          "fallback"
        ];
      };
      # Words from the file are suggested only after three typed letters.
      sources.providers.buffer.min_keyword_length = 3;
      # Argument help while typing a function call.
      signature = {
        enabled = true;
        trigger.show_on_insert = true;
        window.show_documentation = true;
      };
    };
  };
}
