username: { pkgs, ... }: {
  home-manager.users.${username} = {
    services.syncthing = {
      enable = true;
      package = pkgs.syncthing;
    };
  };
}
