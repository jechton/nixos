# Select and jump by code structure: daf deletes a function. "a" takes the whole
# thing, "i" only its inside.
{ mkKeymap, ... }:
let
  call = module: fn: capture: ''
    function()
      require("nvim-treesitter-textobjects.${module}").${fn}("${capture}", "textobjects")
    end
  '';

  # `a` takes the whole thing, `i` only its inside.
  selects =
    key: name: capture:
    map
      (
        variant:
        mkKeymap [ "o" "x" ] (variant.prefix + key)
          (call "select" "select_textobject" "@${capture}.${variant.part}")
          {
            lua = true;
            desc = "${variant.part} ${name}";
          }
      )
      [
        {
          prefix = "a";
          part = "outer";
        }
        {
          prefix = "i";
          part = "inner";
        }
      ];

  jump =
    key: fn: capture: desc:
    mkKeymap [ "n" "o" "x" ] key (call "move" fn "@${capture}.outer") {
      lua = true;
      inherit desc;
    };
in
{
  programs.nvf.settings.vim = {
    # Select and jump by code structure: daf deletes a function.
    # Adds quotes, brackets, tags and next/last variants (an, il). The treesitter
    # keys below (af, ac, aa) are longer mappings and win over its a and i.
    mini.ai.enable = true;

    treesitter.textobjects = {
      enable = true;
      # Selecting jumps forward to the next match when not already inside one.
      setupOpts.select.lookahead = true;
    };

    keymaps =
      selects "f" "function" "function"
      ++ selects "c" "class" "class"
      ++ selects "a" "argument" "parameter"
      ++ [
        (jump "]m" "goto_next_start" "function" "Next function")
        (jump "[m" "goto_previous_start" "function" "Previous function")
        (jump "]]" "goto_next_start" "class" "Next class")
        (jump "[[" "goto_previous_start" "class" "Previous class")
      ];
  };
}
