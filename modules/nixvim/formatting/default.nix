{
  lib,
  pkgs,
  ...
}:
{
  plugins.conform-nvim = {
    enable = true;
    settings = {
      formatters_by_ft = {
        bash = [
          "shellcheck"
          "shellharden"
          "shfmt"
        ];
        cpp = [ "clang_format" ];
        html = [ "superhtml" ];
        javascript = {
          __unkeyed-1 = "prettierd";
          timeout_ms = 2000;
        };
        typescript = {
          __unkeyed-1 = "prettierd";
          timeout_ms = 2000;
        };
        json = {
          __unkeyed-1 = "prettierd";
          timeout_ms = 2000;
        };
        jsonc = {
          __unkeyed-1 = "prettierd";
          timeout_ms = 2000;
        };
        nix = [
          "nixfmt"
          "deadnix"
          "statix"
        ];
        lua = {
          __unkeyed-1 = "stylua";
        };
        toml = [ "toml-sort" ];
      };
      format_on_save = ''
        function(bufnr)
          return { timeout_ms = 200, lsp_fallback = true, lsp_format = "first" }, on_format
          end
      '';
      log_level = "warn";
      notify_on_error = true;
      notify_no_formatters = true;
      formatters = {
        prettierd = {
          command = lib.getExe pkgs.prettierd;
        };
        deadnix = {
          command = lib.getExe pkgs.deadnix;
          stdin = false;
          append_fname = true;
          args = [ "--edit" ];
        };
        statix = {
          command = lib.getExe pkgs.statix;
          stdin = false;
          append_fname = true;
          ignore_exitcode = true;
          args = [
            "fix"
          ];
          stream = "stdout";
        };
        stylua = {
          command = lib.getExe pkgs.stylua;
        };
        superhtml = {
          command = lib.getExe pkgs.superhtml;
        };
        toml-sort = {
          command = lib.getExe pkgs.toml-sort;
        };
      };
    };
  };
}
