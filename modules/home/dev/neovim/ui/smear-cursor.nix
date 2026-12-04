# The cursor leaves a trail when it jumps.
{ pkgs, ... }:
{
  # Works in any truecolor terminal.
  programs.nvf.settings.vim.lazy.plugins."smear-cursor.nvim" = {
    package = pkgs.vimPlugins.smear-cursor-nvim;
    event = [ "DeferredUIEnter" ];
    setupModule = "smear_cursor";
    setupOpts = {
      stiffness = 0.8;
      trailing_stiffness = 0.5;
      distance_stop_animating = 0.5;
    };
  };
}
