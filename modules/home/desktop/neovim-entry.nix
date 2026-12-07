{
  # Nautilus cannot launch Terminal=true entries (the package's nvim.desktop),
  # so this override starts a terminal explicitly.
  xdg.desktopEntries.nvim = {
    name = "Neovim";
    genericName = "Text Editor";
    exec = "ghostty -e nvim %F";
    icon = "nvim";
    terminal = false;
    categories = [
      "Utility"
      "TextEditor"
    ];
    mimeType = [ "text/plain" ];
  };
}
