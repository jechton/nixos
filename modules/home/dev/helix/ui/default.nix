{
  programs.helix.settings.editor = {
    # keep-sorted start block=yes
    bufferline = "multiple";
    color-modes = true;
    gutters = [
      "diagnostics"
      "spacer"
      "line-numbers"
      "spacer"
      "diff"
    ];
    line-number = "relative";
    scrolloff = 15;
    soft-wrap.enable = true;
    # keep-sorted end
  };
}
