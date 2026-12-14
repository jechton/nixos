# Files under /mnt, /tmp and /private are left out of recent files and marks.
{
  # Neovim's default is "!,'100,<50,s10,h,r/tmp/,r/private/". The `r/mnt/` item
  # keeps the bunpi CIFS shares out of oldfiles: the dashboard stats every
  # recent file, and a stat on an unreachable share blocks startup for 20 s.
  programs.nvf.settings.vim.options.shada = "!,'100,<50,s10,h,r/tmp/,r/private/,r/mnt/";
}
