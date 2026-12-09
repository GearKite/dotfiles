{ pkgs, ... }:
{
  home-manager.users.next = {
    imports = [
      ./settings.nix
    ];

    services.swayidle = {
      enable = true;
      package = pkgs.swayidle;
    };
  };
}
