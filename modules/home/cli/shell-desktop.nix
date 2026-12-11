# Shell pieces that only make sense on the desktop hosts: the terminal
# emulator and lazydocker. The shared CLI config is in shell.nix.
{ config, ... }:
{
  programs = {
    ghostty = {
      enable = true;
      settings = {
        # keep-sorted start block=yes
        copy-on-select = "clipboard";
        cursor-invert-fg-bg = true;
        cursor-style = "bar";
        # Iosevka's default glyphs for ambiguous-width symbols are the WWID
        # variant, sized for double-width CJK-adjacent cells; their ink overflows
        # a single terminal cell and overlaps the next character. NWID selects the
        # properly narrow glyphs.
        font-feature = "+NWID";
        keybind = [
          "alt+enter=new_split:right"
          "alt+shift+enter=new_split:down"
          "alt+w=close_surface"
          "alt+shift+left=goto_split:left"
          "alt+shift+right=goto_split:right"
          "alt+up=goto_split:top"
          "alt+down=goto_split:bottom"
          "alt+shift+z=toggle_split_zoom"
          "alt+shift+equal=equalize_splits"
          # Default is toggle_fullscreen; pass the key through to programs instead.
          "ctrl+enter=unbind"
        ];
        mouse-hide-while-typing = true;
        quit-after-last-window-closed = true;
        # home-manager's ghostty module already sets up fish shell integration
        shell-integration-features = "ssh-env";
        unfocused-split-opacity = 0.85;
        window-inherit-working-directory = true;
        window-padding-balance = "equal";
        # Leftover pixels stay plain, so the Neovim statusline keeps its height.
        window-padding-color = "background";
        # keep-sorted end
      };
    };

    lazydocker.enable = !config.burrow.profiles.vm.enable;
  };
}
