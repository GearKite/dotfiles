username:
{ pkgs, config, ... }:
let
  configHome = config.home-manager.users.${username};
in
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
      ../constants.nix
    ];

    programs.alacritty = {
      enable = true;
      package = pkgs.alacritty;
    };

    modules.executable.terminal = "${configHome.programs.alacritty.package}/bin/alacritty";
  };
}
