{ config, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
in
{
  programs.nvf.settings.vim = {
    options = {
      # Line just past the length limit, in projects whose .editorconfig sets one.
      colorcolumn = "+1";

      # Fold marker, number, then signs, as in AstroNvim. The marker comes from
      # FoldMarker below, not foldcolumn, which prints nesting depths. The
      # current line shows its absolute number in CursorLineNr, the rest show a
      # relative number in LineNr, all right-aligned. Wrapped continuation rows
      # (v:virtnum) show no number.
      statuscolumn = "%#FoldColumn#%{v:lua.FoldMarker()}%{% v:virtnum ? '%=' : v:relnum ? '%=%#LineNr#%{v:relnum}' : '%=%#CursorLineNr#%{v:lnum}' %}%s";
    };

    # Dim relative numbers, bright bold current line.
    highlight = {
      LineNr.fg = colors.base03;
      CursorLineNr = {
        fg = colors.base0D;
        bold = true;
      };
    };

    # One cell per line: ▸ on a closed fold, ▾ on the first line of an open one.
    # Start lines come from ufo's fold ranges, since Vim does not say where an
    # open fold starts. Without ufo's ranges it compares fold levels with the
    # line above, which misses a fold that starts right after a sibling.
    luaConfigRC.fold-marker = ''
      local start_lines = {} -- bufnr -> { tick, ranges, set }

      local function ufo_starts(bufnr)
        local ok, fb = pcall(function() return require("ufo.fold.manager"):get(bufnr) end)
        if not ok or not fb or not fb.foldRanges then return nil end
        local tick = vim.b[bufnr].changedtick
        local cached = start_lines[bufnr]
        if not cached or cached.tick ~= tick or cached.ranges ~= fb.foldRanges then
          local set = {}
          for _, range in ipairs(fb.foldRanges) do set[range.startLine + 1] = true end
          cached = { tick = tick, ranges = fb.foldRanges, set = set }
          start_lines[bufnr] = cached
        end
        return cached.set
      end

      function _G.FoldMarker()
        local lnum = vim.v.lnum
        if vim.v.virtnum ~= 0 or vim.fn.foldlevel(lnum) == 0 then return " " end
        if vim.fn.foldclosed(lnum) == lnum then return "▸" end
        local starts = ufo_starts(vim.api.nvim_get_current_buf())
        local is_start = starts and starts[lnum]
          or not starts and vim.fn.foldlevel(lnum) > vim.fn.foldlevel(lnum - 1)
        return is_start and "▾" or " "
      end
    '';
  };
}
