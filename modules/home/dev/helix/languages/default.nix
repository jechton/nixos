{ pkgs, ... }:
{
  # Spell checker shared by the language modules.
  home.packages = [ pkgs.typos-lsp ];

  # Helix has no built-in definition for it.
  programs.helix.languages.language-server.typos.command = "typos-lsp";
}
