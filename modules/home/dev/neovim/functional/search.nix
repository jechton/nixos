{
  programs.nvf.settings.vim = {
    # Lowercase searches ignore case. A capital letter makes them exact.
    searchCase = "smart";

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
