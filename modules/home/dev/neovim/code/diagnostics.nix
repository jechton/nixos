# Errors and warnings show at the end of their line, with a sign beside the line
# number.
{ lib, pkgs, ... }:
let
  icons = import ../_diagnostic-icons.nix;
  sign = level: ''[vim.diagnostic.severity.${lib.toUpper level}] = "\u{${icons.${level}}} ",'';
in
{
  programs.nvf.settings.vim = {
    diagnostics = {
      enable = true;
      config = {
        virtual_text = false; # tiny-inline-diagnostic draws the messages
        severity_sort = true; # errors show before warnings
        signs.text = lib.generators.mkLuaInline ''
          {
            ${lib.concatMapStringsSep "\n" sign (builtins.attrNames icons)}
          }
        '';
      };
    };

    # Draws each diagnostic message in a pill at the end of its line, wrapping
    # long ones. Replaces the built-in virtual text.
    extraPlugins.tiny-inline-diagnostic = {
      package = pkgs.vimPlugins.tiny-inline-diagnostic-nvim;
      setup = ''
        require("tiny-inline-diagnostic").setup({
          preset = "modern",
          options = {
            softwrap = 10, -- default 30 moves messages under the line too early
            -- always_show keeps every line's message visible, not only the cursor line.
            multilines = {
              enabled = true,
              always_show = true,
            },
            show_source = { enabled = true },
          },
        })
      '';
    };
  };
}
