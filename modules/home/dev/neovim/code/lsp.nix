# Language servers: format on save, inline type hints, a lightbulb for code
# actions, and a diagnostics list.
{ lib, ... }:
{
  programs.nvf.settings.vim.lsp = {
    enable = true;
    formatOnSave = true;
    # Off: mini.bracketed owns ]d and [d (navigation/brackets.nix).
    mappings = {
      nextDiagnostic = null;
      previousDiagnostic = null;
    };
    inlayHints.enable = true; # inferred types and parameter names inline
    # Marks lines with a code action by a sign. The number-highlight mode does
    # nothing here: ui/column.nix draws the numbers itself.
    lightbulb = {
      enable = true;
      setupOpts = {
        priority = 20; # covers the diagnostic sign on the cursor line
        sign = {
          enabled = true;
          text = lib.generators.mkLuaInline "\"\\u{F0335} \""; # glyph plus a space, so it does not touch the diagnostic sign
        };
        number.enabled = false;
      };
    };
    trouble.enable = true; # diagnostics list, <leader>ld (buffer) and <leader>lwd (workspace)
    otter-nvim.enable = true; # LSP for code inside other files, <leader>lo
    presets.tailwindcss-language-server.enable = true; # class completion, only in projects with a tailwind config
  };
}
