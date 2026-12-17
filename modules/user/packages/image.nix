username:
{
  pkgs,
  ...
}:
{
  home-manager.users.${username}.home.packages = with pkgs; [
    gimp3
    krita
    darktable
    imagemagick
    exiftool
    inkscape
  ];

}
