username:
{
  pkgs,
  ...
}:
{
  programs.sway = {
    enable = true;
    package = pkgs.swayfx;

    wrapperFeatures.gtk = true;

    # nvidia
    extraOptions = [ "--unsupported-gpu" ];

    extraSessionCommands = ''
      export XDG_CURRENT_DESKTOP=sway
      export XDG_SESSION_TYPE=wayland
      export XDG_SESSION_DESKTOP=sway

      export XCURSOR_THEME=Bibata-Modern-Classic
      export XCURSOR_SIZE=16

      export QT_QPA_PLATFORM="wayland;xcb"
      export QT_QPA_PLATFORMTHEME=qt6ct
      export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
      export QT_AUTO_SCREEN_SCALE_FACTOR=1

      export GDK_SCALE=1
      export MOZ_ENABLE_WAYLAND=1
      export APPIMAGELAUNCHER_DISABLE=1
      export OZONE_PLATFORM=wayland

      export LIBVA_DRIVER_NAME=nvidia
      export GBM_BACKEND=nvidia-drm
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export __GL_VRR_ALLOWED=1

      export WLR_NO_HARDWARE_CURSORS=1
    '';

    extraPackages = with pkgs; [
      swaybg
    ];
  };

  home-manager.users.${username} = {
    imports = [
      ./settings.nix
      ./theme.nix
    ];

    home.packages = with pkgs; [
      cliphist
      pavucontrol
      playerctl
      satty
      wl-clipboard
    ];
  };
}
