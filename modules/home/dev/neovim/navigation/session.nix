{
  # Saves open buffers and splits per project. <leader>qs restores, <leader>ql picks.
  programs.nvf.settings.vim.session.persisted.enable = true;
  # Holds the saved sessions.
  home.persistence."/persist".directories = [ ".local/share/nvf/sessions" ];
}
