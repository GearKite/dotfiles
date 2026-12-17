username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    services.wlsunset = {
      enable = true;
      package = pkgs.wlsunset;
    };
  };
}
