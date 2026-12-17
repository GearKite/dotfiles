username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
    };
  };
}
