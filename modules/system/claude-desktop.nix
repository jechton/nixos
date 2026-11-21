# System side of Claude Desktop. The app and its state are in
# modules/home/dev/claude/claude-desktop.nix.
{ config, lib, ... }:
{
  config = lib.mkIf (!config.burrow.profiles.vm.enable) {
    # Chromium only picks the libsecret backend for desktops it recognizes, so
    # on niri Claude Desktop falls back to unencrypted storage without this.
    environment.variables.CLAUDE_PASSWORD_STORE = "gnome-libsecret";
  };
}
