# The working directory follows the project root. <leader>fp picks a recent
# project.
{ mkKeymap, ... }:
{
  programs.nvf.settings.vim = {
    # Sets the working directory to the project root (git repo, flake.nix and so
    # on), so file and text search cover the whole project.
    projects.project-nvim = {
      enable = true;
      setupOpts = {
        manual_mode = false;
        # The "lsp" method calls vim.lsp.buf_get_clients, which is deprecated.
        detection_methods = [ "pattern" ];
      };
    };

    # project-nvim only ships a telescope picker, so list its history in fzf-lua.
    # Newest first. Changing directory redraws the dashboard's recent files.
    luaConfigRC.projects-picker = ''
      vim.api.nvim_create_user_command("Projects", function()
        local projects = vim.fn.reverse(require("project_nvim").get_recent_projects())
        require("fzf-lua").fzf_exec(projects, {
          prompt = "Projects> ",
          actions = { default = function(selected) vim.cmd.cd(selected[1]) end },
        })
      end, { desc = "Pick a recent project" })
    '';
    keymaps = [
      (mkKeymap "n" "<leader>fp" "<cmd>Projects<cr>" { desc = "Projects"; })
    ];
  };

  # Holds the list of known projects.
  home.persistence."/persist".directories = [ ".local/share/nvf/project_nvim" ];
}
