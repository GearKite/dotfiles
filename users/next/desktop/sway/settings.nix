{
  lib,
  pkgs,
  ...
}:
let
  monitor1 = "GIGA-BYTE TECHNOLOGY CO., LTD. G27Q 21502B003480";
  monitor2 = "Invalid Vendor Codename - RTK 0x1366 0x13660768";

  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [
      coreutils
      grim
      jq
      satty
      slurp
      swayfx
      wl-clipboard
    ];
    text = ''
      set -euo pipefail

      dir="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"
      timestamp="$(date '+%Y-%m-%dT%H-%M-%S')"
      mode="''${1:-output}"

      case "$mode" in
        output)
          output="$(swaymsg -t get_outputs -r | jq -r '.[] | select(.focused) | .name' | head -n1)"
          file="$dir/$timestamp.png"
          if [ -n "$output" ]; then
            grim -o "$output" "$file"
          else
            grim "$file"
          fi
          wl-copy < "$file"
          ;;
        window)
          geometry="$(swaymsg -t get_tree -r | jq -r '.. | objects | select(.focused? == true and .pid? != null) | "\(.rect.x),\(.rect.y) \(.rect.width)x\(.rect.height)"' | head -n1)"
          if [ -z "$geometry" ]; then
            echo "screenshot: no focused window" >&2
            exit 1
          fi
          tmp="$(mktemp --suffix=.png)"
          trap 'rm -f "$tmp"' EXIT
          grim -g "$geometry" "$tmp"
          wl-copy < "$tmp"
          satty --filename "$tmp" --fullscreen --output-filename "$dir/$timestamp-satty.png" || true
          ;;
        region)
          tmp="$(mktemp --suffix=.png)"
          trap 'rm -f "$tmp"' EXIT
          grim -g "$(slurp)" "$tmp"
          wl-copy < "$tmp"
          satty --filename "$tmp" --fullscreen --output-filename "$dir/$timestamp-satty.png" || true
          ;;
        *)
          echo "usage: screenshot [output|window|region]" >&2
          exit 1
          ;;
      esac
    '';
  };

  startup = pkgs.writeShellApplication {
    name = "sway-startup";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      jq
      procps
      swayfx
      util-linux
    ];
    text = ''
      set -uo pipefail

      declare -A target_by_session=()
      declare -A target_by_marker=()
      declare -A moved=()
      counter=0

      window_marker() {
        tr '\0' '\n' < "/proc/$1/environ" 2>/dev/null \
          | grep -m1 '^SWAY_STARTUP_ID=' \
          | cut -d= -f2- \
          || true
      }

      launch() {
        local workspace="$1"
        shift
        local command="$1"

        if ! command -v "$command" >/dev/null 2>&1; then
          echo "sway-startup: $command is not installed, skipping" >&2
          return 0
        fi

        counter=$((counter + 1))
        local marker="sway-startup-$$-$counter"
        local sid

        env SWAY_STARTUP_ID="$marker" setsid "$@" >/dev/null 2>&1 &
        sid=$!

        target_by_session["$sid"]="$workspace"
        target_by_marker["$marker"]="$workspace"
      }

      launch 1 librewolf
      launch 2 alacritty
      launch 11 thunderbird
      launch 12 qbittorrent
      launch 17 simplex-chat-desktop
      launch 17 cwtch
      launch 18 signal-desktop

      if command -v gomuks-web >/dev/null 2>&1; then
        setsid gomuks-web >/dev/null 2>&1 &
      fi

      deadline=$((SECONDS + 30))
      while [ "$SECONDS" -lt "$deadline" ]; do
        while read -r id pid; do
          [ -n "$pid" ] || continue
          [ -z "''${moved[$id]+x}" ] || continue

          sid=""
          marker=""
          workspace=""
          sid="$(ps -o sid= -p "$pid" 2>/dev/null | tr -d ' ')"

          if [ -n "$sid" ] && [ -n "''${target_by_session[$sid]+x}" ]; then
            workspace="''${target_by_session[$sid]}"
          else
            marker="$(window_marker "$pid")"
            if [ -n "$marker" ] && [ -n "''${target_by_marker[$marker]+x}" ]; then
              workspace="''${target_by_marker[$marker]}"
            fi
          fi

          if [ -n "$workspace" ]; then
            swaymsg "[con_id=$id] move container to workspace number $workspace" >/dev/null || true
            moved["$id"]=1
          fi
        done < <(swaymsg -t get_tree -r | jq -r '.. | objects | select(.pid? != null and .pid != 0) | "\(.id) \(.pid)"')
        sleep 0.2
      done
    '';
  };

  workspaceBindings = lib.listToAttrs (
    lib.concatMap (i: [
      {
        name = "Mod4+${toString i}";
        value = "workspace number ${toString i}";
      }
      {
        name = "Mod4+Shift+${toString i}";
        value = "move container to workspace number ${toString i}";
      }
    ]) (lib.range 1 9)
  );

  functionBindings = lib.listToAttrs (
    lib.concatMap (
      i:
      let
        workspace = 10 + i;
      in
      [
        {
          name = "Mod4+F${toString i}";
          value = "workspace number ${toString workspace}";
        }
        {
          name = "Mod4+Shift+F${toString i}";
          value = "move container to workspace number ${toString workspace}";
        }
      ]
    ) (lib.range 1 12)
  );
in
{
  wayland.systemd.target = "sway-session.target";

  systemd.user.services.autotiling = {
    Unit = {
      Description = "Automatic split orientation for Sway";
      PartOf = [ "sway-session.target" ];
      After = [ "sway-session.target" ];
    };
    Service = {
      ExecStart = lib.getExe pkgs.autotiling;
      # Stop instances left over from the old sway exec startup.
      ExecStartPre = [ "-${lib.getExe' pkgs.procps "pkill"} -f '[.]autotiling-wrapped'" ];
      Restart = "on-failure";
      RestartSec = "2s";
    };
    Install.WantedBy = [ "sway-session.target" ];
  };

  wayland.windowManager.sway = {
    enable = true;
    # Use the SwayFX package wrapped by the NixOS module (and its swaymsg).
    package = null;
    xwayland = true;
    systemd.enable = false;
    checkConfig = false;

    config = {
      modifier = "Mod4";
      terminal = lib.getExe pkgs.alacritty;
      menu = lib.getExe pkgs.fuzzel;

      # using ashell already
      bars = [ ];

      defaultWorkspace = null;
      workspaceLayout = "default";
      workspaceAutoBackAndForth = false;

      gaps = {
        inner = 5;
        outer = 0;
      };

      window = {
        border = 1;
        titlebar = false;
      };

      floating = {
        border = 1;
        titlebar = false;
        modifier = "Mod4";
      };

      focus = {
        followMouse = "always";
        mouseWarping = "container";
        newWindow = "smart";
        wrapping = "no";
      };

      colors = {
        focused = {
          border = "#33ccffee";
          background = "#1a1a1a";
          text = "#ffffff";
          indicator = "#33ccffee";
          childBorder = "#33ccffee";
        };
        focusedInactive = {
          border = "#595959aa";
          background = "#1a1a1a";
          text = "#c8c8c8";
          indicator = "#595959aa";
          childBorder = "#595959aa";
        };
        unfocused = {
          border = "#595959aa";
          background = "#1a1a1a";
          text = "#c8c8c8";
          indicator = "#595959aa";
          childBorder = "#595959aa";
        };
        urgent = {
          border = "#cc2222ee";
          background = "#1a1a1a";
          text = "#ffffff";
          indicator = "#cc2222ee";
          childBorder = "#cc2222ee";
        };
        placeholder = {
          border = "#1a1a1a";
          background = "#1a1a1a";
          text = "#c8c8c8";
          indicator = "#1a1a1a";
          childBorder = "#1a1a1a";
        };
        background = "#1a1a1a";
      };

      input = {
        "*" = {
          pointer_accel = "0";
        };
        "type:keyboard" = {
          xkb_layout = "lv";
        };
        "type:touchpad" = {
          natural_scroll = "disabled";
          tap = "enabled";
        };
      };

      keybindings = {
        "Mod4+Return" = "exec ${lib.getExe pkgs.alacritty}";
        "Mod4+q" = "kill";
        "Mod4+m" = "exit";
        "Mod4+e" = "exec ${lib.getExe pkgs.nautilus}";
        "Mod4+t" = "floating toggle";
        "Mod4+f" = "fullscreen toggle";
        "Mod4+Control+Return" = "exec ${lib.getExe pkgs.fuzzel}";
        "Mod4+j" = "layout toggle split";
        "Mod4+b" = "exec librewolf";
        "Mod4+v" =
          "exec ${lib.getExe pkgs.cliphist} list | ${lib.getExe pkgs.fuzzel} -d | ${lib.getExe pkgs.cliphist} decode | ${lib.getExe' pkgs.wl-clipboard "wl-copy"}";
        "Mod4+l" = "exec ${lib.getExe' pkgs.systemd "loginctl"} lock-session";
        "Mod4+Control+l" = "exec sudo halt -f";

        "Print" = "exec ${lib.getExe screenshot} output";
        "Control+Print" = "exec ${lib.getExe screenshot} window";
        "Shift+Print" = "exec ${lib.getExe screenshot} region";

        "Mod4+Left" = "focus left";
        "Mod4+Right" = "focus right";
        "Mod4+Up" = "focus up";
        "Mod4+Down" = "focus down";

        "Mod4+Shift+Left" = "move left";
        "Mod4+Shift+Right" = "move right";
        "Mod4+Shift+Up" = "move up";
        "Mod4+Shift+Down" = "move down";

        "Mod4+0" = "workspace number 10";
        "Mod4+Shift+0" = "move container to workspace number 10";

        "XF86AudioRaiseVolume" =
          "exec ${lib.getExe' pkgs.wireplumber "wpctl"} set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioLowerVolume" =
          "exec ${lib.getExe' pkgs.wireplumber "wpctl"} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "XF86AudioMute" =
          "exec ${lib.getExe' pkgs.wireplumber "wpctl"} set-mute @DEFAULT_AUDIO_SINK@ toggle";

        "Mod4+r" = "mode resize";
      }
      // workspaceBindings
      // functionBindings;

      modes.resize = {
        "Right" = "resize shrink width 30 px";
        "Left" = "resize grow width 30 px";
        "Up" = "resize grow height 30 px";
        "Down" = "resize shrink height 30 px";
        "Escape" = "mode default";
        "Mod4+r" = "mode default";
      };

      assigns = {
        "11" = [
          { app_id = "thunderbird"; }
          { class = "thunderbird"; }
        ];
        "18" = [
          { app_id = "signal"; }
          { app_id = "signal-desktop"; }
          { app_id = "Signal"; }
          { class = "Signal-desktop"; }
          { class = "Signal"; }
        ];
      };

      window.commands = [
        {
          criteria = {
            title = "Qalculate!";
          };
          command = "floating enable, resize set 800 600";
        }
        {
          criteria = {
            app_id = "org.pulseaudio.pavucontrol";
          };
          command = "floating enable, resize set 800 600";
        }
        {
          criteria = {
            class = "org.pulseaudio.pavucontrol";
          };
          command = "floating enable, resize set 800 600";
        }
      ];

      output."*".bg = "${./wallpaper.png} fill";

      startup = [
        {
          command = "${lib.getExe' pkgs.wl-clipboard "wl-paste"} --watch ${lib.getExe pkgs.cliphist} -max-items 30 store";
        }
        {
          command = "${startup}/bin/sway-startup";
        }
      ];
    };

    extraConfigEarly = ''
      include /etc/sway/config.d/*
    '';

    extraConfig = ''
      workspace "1" output "${monitor1}"
      workspace "2" output "${monitor1}"
      workspace "3" output "${monitor1}"
      workspace "11" output "${monitor1}"
      workspace "12" output "${monitor1}"
      workspace "13" output "${monitor1}"
      workspace "14" output "${monitor1}"
      workspace "15" output "${monitor2}"
      workspace "16" output "${monitor2}"
      workspace "17" output "${monitor2}"
      workspace "18" output "${monitor2}"

      corner_radius 10
      blur enable
      blur_xray disable
      blur_radius 3
      blur_passes 1
      shadows enable
      shadow_blur_radius 20
      shadow_color #1a1a1aee
      animation_duration_ms 200

      bindsym --whole-window Mod4+button4 workspace prev_on_output
      bindsym --whole-window Mod4+button5 workspace next_on_output

      bindsym --locked XF86AudioPlay exec ${lib.getExe pkgs.playerctl} play-pause
      bindsym --locked XF86AudioPrev exec ${lib.getExe pkgs.playerctl} previous
      bindsym --locked XF86AudioNext exec ${lib.getExe pkgs.playerctl} next
      bindsym --locked XF86MonBrightnessUp exec sudo ddcutil setvcp 10 + 20
      bindsym --locked XF86MonBrightnessDown exec sudo ddcutil setvcp 10 - 20
    '';
  };

  home.packages = [
    screenshot
    startup
  ];
}
