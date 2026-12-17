username:
{
  config,
  pkgs,
  hostname,
  ...
}:
let
  homeConfig = config.home-manager.users.${username};
in
{
  home-manager.users.${username} = {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      plugins = [
        {
          name = "zsh-nix-shell";
          file = "nix-shell.plugin.zsh";
          src = pkgs.fetchFromGitHub {
            owner = "chisui";
            repo = "zsh-nix-shell";
            rev = "v0.8.0";
            sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
          };
        }
      ];

      shellAliases = {
        ll = "ls -l";
        switch = "sudo nixos-rebuild --flake /etc/nixos#${hostname} switch";
        update = "sudo nixos-rebuild --flake /etc/nixos#${hostname} boot";
        jrnl = " jrnl";
      };
      history = {
        size = 10000;
        path = "${homeConfig.xdg.dataHome}/zsh/history";
      };
      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "direnv"
        ];
        theme = "agnoster";
      };
    };
    programs.pay-respects = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  programs.zsh.enable = true;
  users.users.${username}.shell = pkgs.zsh;
}
