# Hunk: full-screen diff review TUI, run with `hunk diff`. Themed from stylix,
# which has no hunk target.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.lib.stylix) colors;
  c = colors.withHashtag;

  # Background tinted toward an accent, `percent` of the way.
  tint =
    base: percent:
    let
      channel =
        name:
        let
          from = lib.toInt colors."base00-rgb-${name}";
          to = lib.toInt colors."${base}-rgb-${name}";
        in
        lib.fixedWidthString 2 "0" (lib.toHexString ((from * (100 - percent) + to * percent) / 100));
    in
    "#${channel "r"}${channel "g"}${channel "b"}";

  added = tint "base0B" 15;
  removed = tint "base08" 15;
  moved = tint "base0D" 15;
in
{
  home.packages = [ pkgs.hunk ];

  # Teaches Claude Code to read and annotate a running hunk session.
  programs.claude-code.skills.hunk-review = "${pkgs.hunk}/skills/hunk-review";

  xdg.configFile."hunk/config.toml".source = (pkgs.formats.toml { }).generate "hunk-config.toml" {
    theme = "custom";
    agent_notes = true;
    watch = true;
    wrap_lines = true;
    custom_theme = {
      label = "Stylix";
      base = "gruvbox-dark-medium";

      # keep-sorted start
      accent = c.base0D;
      accentMuted = c.base02;
      addedBg = added;
      addedContentBg = tint "base0B" 30;
      addedSignColor = c.base0B;
      background = c.base00;
      badgeAdded = c.base0B;
      badgeNeutral = c.base04;
      badgeRemoved = c.base08;
      border = c.base02;
      contextBg = c.base00;
      contextContentBg = c.base00;
      fileDeleted = c.base08;
      fileModified = c.base0A;
      fileNew = c.base0B;
      fileRenamed = c.base0D;
      fileUntracked = c.base0C;
      lineNumberBg = c.base00;
      lineNumberFg = c.base03;
      movedAddedBg = moved;
      movedRemovedBg = tint "base0E" 15;
      muted = c.base04;
      noteBackground = c.base01;
      noteBorder = c.base0E;
      noteTitleBackground = c.base02;
      noteTitleText = c.base05;
      panel = c.base01;
      panelAlt = c.base01;
      removedBg = removed;
      removedContentBg = tint "base08" 30;
      removedSignColor = c.base08;
      selectedHunk = c.base02;
      text = c.base05;
      # keep-sorted end

      # TextMate scope names, mapped the way base16 assigns syntax colors.
      syntax_scopes = {
        # keep-sorted start
        "comment" = c.base03;
        "constant" = c.base09;
        "entity.name.function" = c.base0D;
        "entity.name.type" = c.base0A;
        "keyword" = c.base0E;
        "keyword.operator" = c.base05;
        "punctuation" = c.base05;
        "storage" = c.base0E;
        "string" = c.base0B;
        "support.function" = c.base0C;
        "variable" = c.base05;
        # keep-sorted end
      };
    };
  };
}
