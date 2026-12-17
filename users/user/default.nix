_:
let
  userModule = name: (import ../../modules/user/${name}) "user";
in
{
  config = {
    users.users.user = {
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
      ];
    };

    home-manager.users.user = {
      home.stateVersion = "26.11";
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
