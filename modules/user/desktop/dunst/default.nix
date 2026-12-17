username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    services.dunst = {
      enable = true;
      package = pkgs.dunst;
    };
  };
}
