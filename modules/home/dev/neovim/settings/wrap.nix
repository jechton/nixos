# Long lines wrap at word boundaries. j, k and the arrows move by screen line.
{ lib, mkKeymap, ... }:
let
  # Each key and the motion it stands for.
  arrows = {
    "<Down>" = "j";
    "<Up>" = "k";
  };
  motions = arrows // {
    j = "j";
    k = "k";
  };
in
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
      lib.mapAttrsToList (
        key: motion:
        mkKeymap [ "n" "x" ] key "v:count == 0 ? 'g${motion}' : '${motion}'" {
          expr = true;
          silent = true;
        }
      ) motions
      # Insert mode arrows too. blink.cmp takes them while its menu is open and
      # falls back to these.
      ++ lib.mapAttrsToList (key: motion: mkKeymap "i" key "<C-o>g${motion}" { silent = true; }) arrows;
  };
}
