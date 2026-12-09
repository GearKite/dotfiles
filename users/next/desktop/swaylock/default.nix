{ pkgs, ... }:
{
  home-manager.users.next = {
    imports = [
      ./settings.nix
    ];

    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
    };
  };
}
