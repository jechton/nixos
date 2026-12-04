# Lowercase searches ignore case, a capital letter makes them exact. :s previews
# live. Esc clears highlights.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    # Lowercase searches ignore case. A capital letter makes them exact.
    searchCase = "smart";
    options.inccommand = "split"; # live :s preview, with a window listing every match

    keymaps = [
      (mkKeymap "n" "<Esc>" "<cmd>nohlsearch<cr>" { desc = "Clear search highlight"; })
    ];
  };
}
