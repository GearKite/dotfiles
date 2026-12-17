{ config, ... }:
let
  # Import a shared module from modules/user/, scoped to this user.
  # Other users can pick parts of modules/user/ the same way, e.g.
  # (import ../../modules/user/shell) "tunnel"
  userModule = name: (import ../../modules/user/${name}) "next";
in
{
  config = {
    users.users.next = {
      isNormalUser = true;

      extraGroups = [
        "networkmanager"
        "wheel"
        "docker"
        "libvirtd"
        "adbusers"
        "scanner"
        "lp"
        "dialout"
        config.hardware.i2c.group # monitor brightness
      ];
    };

    home-manager.users.next = {
      home.stateVersion = "24.05";
      programs.home-manager.enable = true;

      imports = [ (userModule "calendar") ];
    };
  };

  imports = [
    (userModule "alacritty")
    (userModule "browser")
    (userModule "desktop")
    ../../modules/user/editor
    (userModule "shell")
    (userModule "syncthing")

    (userModule "packages")
  ];
}
