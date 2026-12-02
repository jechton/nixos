# vimhjkl: learn vim in the terminal with spaced repetition.
{ pkgs, ... }:
{
  home.packages = [ pkgs.vimhjkl ];

  # progress.json and config.json live here.
  home.persistence."/persist".directories = [ ".local/share/vimhjkl" ];
}
