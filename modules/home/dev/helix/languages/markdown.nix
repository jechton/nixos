{ pkgs, ... }:
{
  home.packages = [ pkgs.marksman ];

  programs.helix.languages.language = [
    {
      name = "markdown";
      language-servers = [
        "marksman"
        "typos"
      ];
    }
  ];
}
