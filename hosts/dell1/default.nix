_: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    ../../modules/host/bluetooth
    ../../modules/host/laptop

    ../../users/user
  ];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = { };

  system.stateVersion = "26.11"; # Did you read the comment?
}
