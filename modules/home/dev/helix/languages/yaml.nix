{ pkgs, ... }:
{
  home.packages = [
    # keep-sorted start
    pkgs.prettier
    pkgs.yaml-language-server
    # keep-sorted end
  ];

  programs.helix.languages.language = [
    {
      name = "yaml";
      language-servers = [
        "yaml-language-server"
        "typos"
      ];
      formatter = {
        command = "prettier";
        args = [
          "--parser"
          "yaml"
        ];
      };
      auto-format = true;
    }
  ];
}
