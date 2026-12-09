{ lib, pkgs, ... }:
{
  services.swayidle = {
    timeouts = [
      # Locking
      {
        timeout = 300;
        command = "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
      }

      # Display
      {
        timeout = 330;
        command = "${lib.getExe' pkgs.swayfx "swaymsg"} 'output * dpms off'";
        resumeCommand = "${lib.getExe' pkgs.swayfx "swaymsg"} 'output * dpms on'";
      }

      # Keyboard backlight
      {
        timeout = 180;
        command = "${lib.getExe pkgs.brightnessctl} -sd rgb:kbd_backlight set 0";
        resumeCommand = "${lib.getExe pkgs.brightnessctl} -rd rgb:kbd_backlight";
      }
    ];

    events = {
      before-sleep = "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
      lock = "${lib.getExe' pkgs.procps "pidof"} swaylock || ${lib.getExe pkgs.swaylock-effects} -f";
      after-resume = "${lib.getExe' pkgs.swayfx "swaymsg"} 'output * dpms on'";
    };
  };
}
