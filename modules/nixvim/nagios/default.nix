{ pkgs, inputs, ... }: {
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      name = "nagios-syntax";
      src = inputs.nagios-syntax;
    })
  ];

  extraConfigLua = ''
    vim.filetype.add({
      filename = { ["nagios.cfg"] = "nagios" },
      pattern = { [".*/nagios/.*%.cfg"] = "nagios" },
    })
  '';
}
