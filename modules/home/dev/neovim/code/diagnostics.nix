{ pkgs, ... }:
{
  programs.nvf.settings.vim = {
    diagnostics = {
      enable = true;
      config = {
        virtual_text = false; # tiny-inline-diagnostic draws the messages
        signs = true; # icon beside the line number
        severity_sort = true; # errors show before warnings
      };
    };

    # Draws each diagnostic message in a pill at the end of its line, wrapping
    # long ones. Replaces the built-in virtual text.
    extraPlugins.tiny-inline-diagnostic = {
      package = pkgs.vimPlugins.tiny-inline-diagnostic-nvim;
      setup = ''
        require("tiny-inline-diagnostic").setup({
          preset = "modern",
          options = { multilines = { enabled = true } },
        })
      '';
    };
  };
}
