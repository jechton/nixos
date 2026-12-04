# Debugger with side panels, under <leader>d and the usual IDE function keys.
# Each language needs an adapter.
{ lib, mkKeymap, ... }:
let
  map =
    mode: key: desc: action:
    mkKeymap mode key "function() ${action} end" {
      inherit desc;
      lua = true;
    };
  dap =
    key: desc: call:
    map "n" key desc "require('dap').${call}";
  conditional = key: dap key "Conditional breakpoint" ''set_breakpoint(vim.fn.input("Condition: "))'';
in
{
  programs.nvf.settings.vim = {
    debugger.nvim-dap = {
      enable = true;
      ui.enable = true;
    };

    # An icon per breakpoint type and for the stopped line, replacing nvf's emoji.
    luaConfigRC.dap-signs = lib.hm.dag.entryAfter [ "pluginConfigs" ] ''
      for name, sign in pairs({
        DapBreakpoint = { "\u{F192}", "DiagnosticInfo" },
        DapBreakpointCondition = { "\u{F059}", "DiagnosticInfo" },
        DapLogPoint = { "\u{F06FF}", "DiagnosticInfo" },
        DapBreakpointRejected = { "\u{F06A}", "DiagnosticError" },
        DapStopped = { "\u{F0055}", "DiagnosticWarn" },
      }) do
        vim.fn.sign_define(name, { text = sign[1], texthl = sign[2] })
      end
    '';

    # Function keys as in most IDEs. Terminals without the extended key protocol
    # send Shift-F5 as F17, Ctrl-F5 as F29, Shift-F9 as F21, Shift-F11 as F23.
    keymaps = [
      (dap "<F5>" "Debug: start or continue" "continue()")
      (dap "<S-F5>" "Debug: stop" "terminate()")
      (dap "<F17>" "Debug: stop" "terminate()")
      (dap "<C-F5>" "Debug: restart" "restart()")
      (dap "<F29>" "Debug: restart" "restart()")
      (dap "<F6>" "Debug: pause" "pause()")
      (dap "<F9>" "Toggle breakpoint" "toggle_breakpoint()")
      (conditional "<S-F9>")
      (conditional "<F21>")
      (conditional "<leader>dB")
      (dap "<F10>" "Step over" "step_over()")
      (dap "<F11>" "Step into" "step_into()")
      (dap "<S-F11>" "Step out" "step_out()")
      (dap "<F23>" "Step out" "step_out()")
      (dap "<leader>dC" "Clear breakpoints" "clear_breakpoints()")
      (map [ "n" "x" ] "<leader>dE" "Evaluate expression" "require('dapui').eval()")
    ];
  };
}
