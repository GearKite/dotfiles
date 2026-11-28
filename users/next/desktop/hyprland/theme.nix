{
  config,
  pkgs,
  ...
}:
let
  catppuccinGtk = pkgs.catppuccin-gtk.override {
    accents = [ "mauve" ];
    variant = "mocha";
    size = "standard";
  };

  catppuccinThemeName = "catppuccin-mocha-mauve-standard";

  catppuccinKvantum = pkgs.catppuccin-kvantum.override {
    variant = "mocha";
    accent = "mauve";
  };

  kvantumTheme = "catppuccin-mocha-mauve";
in
{
  imports = [
    ../../constants.nix
  ];

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  gtk = {
    enable = true;

    theme = {
      package = catppuccinGtk;
      name = catppuccinThemeName;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };

    gtk4.theme = {
      package = catppuccinGtk;
      name = catppuccinThemeName;
    };

    iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };

    font = {
      name = "Sans";
      size = 11;
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style = {
      name = "kvantum";
      package = pkgs.qt6Packages.qtstyleplugin-kvantum;
    };
  };

  xdg.configFile = {
    "Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=${kvantumTheme}
    '';

    "Kvantum/${kvantumTheme}".source = "${catppuccinKvantum}/share/Kvantum/${kvantumTheme}";
  };

  wayland.windowManager.hyprland.settings.env = [
    {
      _args = [
        "HYPRCURSOR_THEME"
        config.home.pointerCursor.name
      ];
    }
    {
      _args = [
        "HYPRCURSOR_SIZE"
        config.home.pointerCursor.size
      ];
    }
    {
      _args = [
        "XCURSOR_THEME"
        config.home.pointerCursor.name
      ];
    }
    {
      _args = [
        "XCURSOR_SIZE"
        config.home.pointerCursor.size
      ];
    }
  ];

  home.packages = with pkgs; [
    catppuccin
    catppuccinKvantum
    qt6Packages.qt6ct
    qt6Packages.qtstyleplugin-kvantum
  ];
}
