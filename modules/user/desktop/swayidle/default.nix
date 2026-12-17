username:
{ pkgs, ... }:
{
  home-manager.users.${username} = {
    imports = [
      ./settings.nix
    ];

    services.swayidle = {
      enable = true;
      package = pkgs.swayidle;
    };
  };
}
