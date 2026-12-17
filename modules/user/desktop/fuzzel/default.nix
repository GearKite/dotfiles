username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    programs.fuzzel = {
      enable = true;
      package = pkgs.fuzzel;
    };
  };
}
