{
  programs.nvf.settings.vim.diagnostics = {
    enable = true;
    config = {
      virtual_text.current_line = false; # message at the end of other lines
      virtual_lines.current_line = true; # full message under the current line
      signs = true; # icon beside the line number
      severity_sort = true; # errors show before warnings
    };
  };
}
