username: {
  imports = [
    ((import ./ashell) username)
    ((import ./dunst) username)
    ((import ./fuzzel) username)
    ((import ./kanshi) username)
    ((import ./polkitagent) username)
    ((import ./sway) username)
    ((import ./swayidle) username)
    ((import ./swaylock) username)
    ((import ./wlogout) username)
    ((import ./wlsunset) username)

    ((import ./default-apps.nix) username)
  ];
}
