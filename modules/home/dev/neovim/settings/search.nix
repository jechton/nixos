{
  programs.nvf.settings.vim = {
    # Lowercase searches ignore case. A capital letter makes them exact.
    searchCase = "smart";
    options.inccommand = "split"; # live :s preview, with a window listing every match

    keymaps = [
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<cr>";
        desc = "Clear search highlight";
      }
    ];
  };
}
