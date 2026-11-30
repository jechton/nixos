{ pkgs, ... }:
{
  home.packages = [ pkgs.wl-clipboard ];

  programs.helix.settings = {
    editor.clipboard-provider = "wayland";
    keys = {
      normal = {
        # keep-sorted start block=yes
        "P" = "paste_clipboard_before";
        "d" = [
          "yank_to_clipboard"
          "delete_selection_noyank"
        ];
        "p" = "paste_clipboard_after";
        "y" = "yank_to_clipboard";
        # keep-sorted end
      };
      select = {
        # keep-sorted start block=yes
        "d" = [
          "yank_to_clipboard"
          "delete_selection_noyank"
          "normal_mode"
        ];
        "p" = "replace_selections_with_clipboard";
        "y" = [
          "yank_to_clipboard"
          "normal_mode"
        ];
        # keep-sorted end
      };
    };
  };
}
