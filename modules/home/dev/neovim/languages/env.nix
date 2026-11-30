{ lib, ... }:
{
  programs.nvf.settings.vim = {
    languages.env.enable = true;

    # nvf only sets the command. dotenv-linter 4 needs the `check` subcommand,
    # and nvim-lint needs a parser for its "file:line Check: message" output.
    diagnostics.nvim-lint.linters.dotenv-linter = {
      args = [
        "check"
        "--plain"
        "--skip-updates"
      ];
      ignore_exitcode = true;
      parser = lib.generators.mkLuaInline ''
        require("lint.parser").from_pattern(
          "^.-:(%d+) (%a+): (.*)$",
          { "lnum", "code", "message" },
          nil,
          { source = "dotenv-linter", severity = vim.diagnostic.severity.WARN }
        )
      '';
    };
  };
}
