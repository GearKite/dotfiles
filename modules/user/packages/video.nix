username:
{
  pkgs,
  config,
  inputs,
  ...
}:
{
  home-manager.users.${username}.home.packages = with pkgs; [
    (pkgs.wrapOBS {
      plugins =
        with pkgs.obs-studio-plugins;
        [
          wlrobs
          obs-backgroundremoval
          obs-pipewire-audio-capture
          obs-vaapi
        ]
        ++ [ inputs.self.packages.${pkgs.system}.scrcpy-camera ];
    })

    yt-dlp
    ffmpeg-full
    easyeffects
    qjackctl
    tenacity

    stremio-linux-shell
  ];

  allowed-unfree = [
    "stremio-linux-shell"
  ];

  # OBS virtual cam
  boot.extraModulePackages = with config.boot.kernelPackages; [
    #v4l2loopback
  ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
  '';
  security.polkit.enable = true;
}
