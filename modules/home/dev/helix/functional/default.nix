{
  programs.helix.settings.editor = {
    # keep-sorted start block=yes
    auto-format = true;
    mouse = true;
    trim-trailing-whitespace = true;
    # keep-sorted end
  };

  programs.helix.settings.keys = {
    normal = {
      # keep-sorted start block=yes
      "A-down" = [
        "extend_to_line_bounds"
        "delete_selection"
        "paste_after"
      ];
      "A-up" = [
        "extend_to_line_bounds"
        "delete_selection"
        "move_line_up"
        "paste_before"
      ];
      "C-s" = ":write";
      # keep-sorted end
    };
    insert."C-s" = [
      "normal_mode"
      ":write"
    ];
    select = {
      # keep-sorted start block=yes
      "A-down" = [
        "extend_to_line_bounds"
        "delete_selection"
        "paste_after"
      ];
      "A-up" = [
        "extend_to_line_bounds"
        "delete_selection"
        "move_line_up"
        "paste_before"
      ];
      # keep-sorted end
    };
  };
}
