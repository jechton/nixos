# Completion menu with snippets and emoji (after ":"). Tab moves between snippet
# fields. Ctrl-j, Ctrl-k and the arrows pick from the menu.
{ lib, ... }:
let
  # Each action is tried in turn, then the key does its usual job.
  chain = actions: actions ++ [ "fallback" ];
in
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
      keymap = {
        "<Tab>" = lib.mkForce (chain [
          "snippet_forward"
          "select_next"
        ]);
        "<S-Tab>" = lib.mkForce (chain [
          "snippet_backward"
          "select_prev"
        ]);
        "<C-j>" = chain [ "select_next" ];
        "<C-k>" = chain [ "select_prev" ];
        "<Down>" = chain [ "select_next" ];
        "<Up>" = chain [ "select_prev" ];
      };
      # Words from the file are suggested only after three typed letters.
      sources.providers.buffer.min_keyword_length = 3;
      # friendly-snippets keeps the common JS snippets (clg, fori, imp) in the
      # javascript set only. TypeScript gets just class and interface ones, and
      # astro gets html. Extend each so they get the JS set too.
      # Own snippets (shared with Zed) sit in ../../snippets/<filetype>.json.
      sources.providers.snippets.opts.search_paths = [ "${../../snippets}" ];
      sources.providers.snippets.opts.extended_filetypes = {
        astro = [
          "typescript"
          "javascript"
        ];
        typescript = [ "javascript" ];
        typescriptreact = [ "javascript" ];
      };
      # Argument help while typing a function call.
      signature = {
        enabled = true;
        trigger.show_on_insert = true;
        window.show_documentation = true;
      };
    };
  };
}
