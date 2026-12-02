{
  programs.nvf.settings.vim = {
    # Long lines wrap at word boundaries, not mid-word.
    options = {
      linebreak = true;
      breakindent = true; # wrapped lines keep their indent
    };

    # j, k and the Up and Down arrows move by screen line. With a count (5j) they
    # move by real line, so relative line numbers still work.
    keymaps =
      map
        (m: {
          mode = [
            "n"
            "x"
          ];
          inherit (m) key;
          action = "v:count == 0 ? 'g${m.motion}' : '${m.motion}'";
          expr = true;
          silent = true;
        })
        [
          {
            key = "j";
            motion = "j";
          }
          {
            key = "k";
            motion = "k";
          }
          {
            key = "<Down>";
            motion = "j";
          }
          {
            key = "<Up>";
            motion = "k";
          }
        ]
      # Insert mode arrows too. blink.cmp takes them while its menu is open and
      # falls back to these.
      ++ [
        {
          mode = "i";
          key = "<Down>";
          action = "<C-o>gj";
          silent = true;
        }
        {
          mode = "i";
          key = "<Up>";
          action = "<C-o>gk";
          silent = true;
        }
      ];
  };
}
