{
  programs.helix.settings.editor = {
    # keep-sorted start block=yes
    statusline = {
      left = [
        "mode"
        "spinner"
        "read-only-indicator"
        "file-modification-indicator"
      ];
      center = [ "file-name" ];
      right = [
        "diagnostics"
        "spacer"
        "version-control"
        "spacer"
        "selections"
        "spacer"
        "position"
        "spacer"
        "file-type"
      ];
      mode = {
        normal = "N 󰅨";
        insert = "I 󰏪";
        select = "S 󰒉";
      };
    };
    # keep-sorted end
  };
}
