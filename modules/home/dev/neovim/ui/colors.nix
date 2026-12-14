# Color codes are highlighted in their color, including CSS variable uses like
# var(--text), which show the color of their definition. :CccPick opens a
# color picker.
{
  programs.nvf.settings.vim = {
    # Highlighting. Resolves var(--x) to its definition, which ccc's highlighter can't.
    ui.nvim-highlight-colors.enable = true;

    # Picker only (:CccPick). Its highlighter is off so colors aren't drawn twice.
    utility.ccc = {
      enable = true;
      setupOpts.highlighter.auto_enable = false;
    };
  };
}
