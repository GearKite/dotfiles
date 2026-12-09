{ pkgs, ... }:
{
  home-manager.users.next = {
    imports = [
      ./settings.nix
    ];

    services.wlsunset = {
      enable = true;
      package = pkgs.wlsunset;
    };
  };
}
