{
  programs.nvf.settings.vim = {
    # Long lines wrap at word boundaries, not mid-word.
    options = {
      linebreak = true;
      breakindent = true; # wrapped lines keep their indent
    };

    # j and k move by screen line. With a count (5j) they move by real line,
    # so relative line numbers still work.
    keymaps =
      map
        (key: {
          mode = [
            "n"
            "x"
          ];
          inherit key;
          action = "v:count == 0 ? 'g${key}' : '${key}'";
          expr = true;
          silent = true;
        })
        [
          "j"
          "k"
        ];
  };
}
