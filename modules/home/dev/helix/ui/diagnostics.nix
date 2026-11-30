{
  programs.helix.settings.editor = {
    # keep-sorted start block=yes
    end-of-line-diagnostics = "hint";
    inline-diagnostics = {
      cursor-line = "info";
      other-lines = "error";
    };
    lsp = {
      # keep-sorted start block=yes
      display-color-swatches = true;
      display-inlay-hints = true;
      display-messages = true;
      display-progress-messages = true;
      # keep-sorted end
    };
    # keep-sorted end
  };
}
