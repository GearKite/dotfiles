username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    services.kanshi = {
      enable = true;
      package = pkgs.kanshi;
    };
  };
}
