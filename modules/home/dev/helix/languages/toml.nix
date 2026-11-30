{ pkgs, ... }:
{
  home.packages = [ pkgs.tombi ];

  # Helix has no built-in definition for it.
  programs.helix.languages.language-server.tombi = {
    command = "tombi";
    args = [ "lsp" ];
  };

  programs.helix.languages.language = [
    {
      name = "toml";
      language-servers = [
        "tombi"
        "typos"
      ];
      auto-format = true;
    }
  ];
}
