{ lib, pkgs, ... }:
let
  # djlint only indents with spaces, so files indented with tabs are converted back.
  # lazy: this also converts four leading spaces inside <pre> in those files.
  djlintKeepTabs = pkgs.writeShellScript "djlint-keep-tabs" ''
    set -o pipefail
    input=$(cat)
    djlint() { ${lib.getExe pkgs.djlint} --profile=nunjucks "$@" --reformat -; }
    if grep -q $'^\t' <<<"$input"; then
      djlint --indent 4 <<<"$input" | ${lib.getExe' pkgs.coreutils "unexpand"} --first-only --tabs=4
    else
      djlint <<<"$input"
    fi
  '';
in
{
  programs.nvf.settings.vim = {
    # The html module supplies the grammar for the HTML between template tags.
    languages.jinja.enable = true;

    formatter.conform-nvim = {
      enable = true;
      setupOpts = {
        formatters.djlint_nunjucks.command = "${djlintKeepTabs}";
        formatters_by_ft.jinja = [ "djlint_nunjucks" ];
      };
    };

    # Eleventy feeds templates from front matter and data files, which the server
    # cannot see, and resolves template names from the includes folder.
    lsp.servers.jinja-lsp.before_init = lib.generators.mkLuaInline ''
      function(params)
        local root = _G.eleventy_root(0)
        if not root then
          return
        end
        -- lazy: assumes the default includes folder, under src/ or the root.
        local includes = root .. "/src/_includes"
        if not vim.uv.fs_stat(includes) then
          includes = root .. "/_includes"
        end
        params.initializationOptions = {
          templates = includes,
          hide_undefined = true,
          template_extensions = { "njk" },
        }
      end
    '';

    # nvim-treesitter has no indents for the HTML inside a template.
    treesitter.indent.excludes = [ "jinja" ];

    lsp.servers.emmet-language-server = {
      enable = true;
      cmd = [
        (lib.getExe pkgs.emmet-language-server)
        "--stdio"
      ];
      filetypes = [ "jinja" ];
    };

    # Eleventy renders Markdown through Nunjucks too.
    additionalRuntimePaths = [
      (pkgs.writeTextDir "queries/markdown/injections.scm" ''
        ;; extends
        (((inline) @injection.content
          (#lua-match? @injection.content "{[{%%#]")
          (#eleventy? @injection.content))
          (#set! injection.language "jinja")
          (#set! injection.include-children))
      '').outPath
    ];

    luaConfigRC.nunjucks-editing = ''
      vim.treesitter.query.add_predicate("eleventy?", function(_, _, source)
        return type(source) == "number" and _G.eleventy_root(source) ~= nil
      end, { force = true })

      -- HTML indenting, plus one level inside template blocks.
      local openers = { block = true, ["for"] = true, ["if"] = true, ["elif"] = true, ["else"] = true,
        macro = true, call = true, filter = true, raw = true, asyncEach = true, asyncAll = true }
      local function tag(line)
        return line:match("^%s*{%%[-+]?%s*(%a+)")
      end
      function _G.jinja_indent()
        local lnum = vim.v.lnum
        local indent = vim.fn.HtmlIndent()
        local previous = vim.fn.getline(vim.fn.prevnonblank(lnum - 1))
        local opened = tag(previous)
        if opened and openers[opened] and not previous:find("{%%[-+]?%s*end") then
          indent = indent + vim.fn.shiftwidth()
        end
        local current = tag(vim.fn.getline(lnum))
        if current and (current:match("^end") or current == "else" or current == "elif") then
          indent = indent - vim.fn.shiftwidth()
        end
        return math.max(indent, 0)
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "jinja",
        callback = function()
          vim.b.did_indent = nil
          vim.cmd("runtime! indent/html.vim")
          vim.bo.indentexpr = "v:lua.jinja_indent()"
          vim.bo.indentkeys = vim.bo.indentkeys .. ",=end,=else,=elif"
          -- Pairs for % to jump between.
          vim.b.match_words = table.concat({
            [[<!--:-->]],
            [[<\@<=\([^/!][^ \t>]*\)[^>]*\%(>\|$\):<\@<=/\1>]],
            [[{%-\?\s*if\>:{%-\?\s*elif\>:{%-\?\s*else\>:{%-\?\s*endif\>]],
            [[{%-\?\s*for\>:{%-\?\s*else\>:{%-\?\s*endfor\>]],
            [[{%-\?\s*block\>:{%-\?\s*endblock\>]],
            [[{%-\?\s*macro\>:{%-\?\s*endmacro\>]],
            [[{%-\?\s*call\>:{%-\?\s*endcall\>]],
            [[{%-\?\s*filter\>:{%-\?\s*endfilter\>]],
          }, ",")
        end,
      })
    '';

    # Nunjucks is close enough to Jinja to share its support. Eleventy also
    # renders .html files as Nunjucks, which Neovim would detect as Django or HTML.
    luaConfigRC.nunjucks = ''
      function _G.eleventy_root(source)
        return vim.fs.root(source, {
          ".eleventy.js",
          "eleventy.config.js",
          "eleventy.config.cjs",
          "eleventy.config.mjs",
          "eleventy.config.ts",
        })
      end

      vim.filetype.add({
        extension = { njk = "jinja", nunjucks = "jinja" },
        pattern = {
          [".*%.html"] = function(path, bufnr)
            local root = _G.eleventy_root(bufnr)
            if not root then
              return
            end
            -- Built pages are plain HTML.
            local relative = path:sub(#root + 2)
            if not (vim.startswith(relative, "dist/") or vim.startswith(relative, "_site/")) then
              return "jinja"
            end
          end,
        },
      })

      -- Tag closing and commenting, which the jinja filetype lacks.
      require("nvim-ts-autotag.config.init"):add_alias("jinja", "html")
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "jinja",
        callback = function()
          vim.bo.commentstring = "{# %s #}"
        end,
      })
    '';
  };
}
