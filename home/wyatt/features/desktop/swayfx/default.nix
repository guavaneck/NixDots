{
  lib,
  pkgs,
  config,
  ...
}: let
  mod = "Mod4";

  left = "h";
  down = "j";
  up = "k";
  right = "l";
in {
  imports = [
    ./waybar.nix
  ];

  services.elephant = {
    enable = true;
    settings.providers = {
      default = ["desktopapplications"];
      empty = ["desktopapplications"];
      max_results = 50;
      prefixes = [
        {
          prefix = "/";
          provider = "files";
        }
        {
          prefix = "~";
          provider = "files";
        }
      ];
    };
  };

  services.walker = {
    enable = true;
    systemd.enable = true;
    settings = {
      theme = "minimal";
      close_when_open = true;
      click_to_close = true;
      force_keyboard_focus = true;
      hide_action_hints = true;
      hide_quick_activation = true;
      placeholders = {
        default = {
          input = "Launch application";
          list = "No applications found";
        };
        files = {
          input = "Browse files";
          list = "No files found";
        };
      };
    };
    theme = {
      name = "minimal";
      style = ''
        @define-color background #303030;
        @define-color foreground #eeeeee;
        @define-color selected #484848;

        * {
          all: unset;
          font-family: ${config.fontProfiles.monospace.name};
          font-size: ${toString config.fontProfiles.monospace.size}px;
        }

        scrollbar {
          opacity: 0;
        }

        .box-wrapper {
          background: @background;
          border: 1px solid #202020;
          border-radius: 0;
          box-shadow: none;
          padding: 0;
        }

        .input {
          background: #282828;
          border-bottom: 1px solid #181818;
          caret-color: @foreground;
          color: @foreground;
          padding: 6px 8px;
        }

        .input placeholder,
        .item-subtext {
          opacity: 0.55;
        }

        .list,
        .placeholder,
        .elephant-hint,
        .preview,
        .preview-box {
          color: @foreground;
        }

        .item-box {
          border-radius: 0;
          padding: 4px 8px;
        }

        child:selected .item-box,
        row:selected .item-box {
          background: @selected;
        }

        .normal-icons {
          -gtk-icon-size: 16px;
        }

        .large-icons {
          -gtk-icon-size: 24px;
        }

        .preview {
          border-left: 1px solid #202020;
          border-radius: 0;
          padding-left: 8px;
        }

        .error {
          background: #8c3333;
          color: @foreground;
          padding: 4px 8px;
        }
      '';
    };
  };

  # Home Manager imports the compositor environment before starting this target.
  systemd.user.services = let
    swaySession = {
      Install.WantedBy = lib.mkForce ["sway-session.target"];
      Unit.PartOf = lib.mkForce ["sway-session.target"];
    };
  in {
    walker = swaySession;
    elephant = swaySession;
  };

  home.packages = with pkgs; [
    wofi
    cliphist
    wl-clipboard
    grim
    slurp
  ];

  wayland.windowManager.sway = {
    enable = true;
    package = pkgs.swayfx;
    checkConfig = false;

    systemd.enable = true;

    extraConfig = ''
      # ---- Window ----
      corner_radius 20
      gaps inner 10

      bar {
        mode invisible

      }
      shadows enable
      shadow_blur_radius 20
      blur enable
      blur_radius 5
      blur_passes 2

      default_border pixel 2
      default_floating_border pixel 2
      for_window [class=".*"] dim_inactive_colors.unfocused-hovered #000000FF
      for_window [app_id=".*"] dim_inactive_colors.unfocused-hovered #000000FF

      # Godot exposes its XWayland popups as normal windows. Keep the main
      # "… - Godot Engine" editor tiled, and float its auxiliary windows.
      for_window [class="^Godot$" title="^(?!.*Godot Engine$).*$"] floating enable

      mouse_warping container
      focus_wrapping yes
    '';

    config = {
      modifier = "Mod4";
      terminal = "${pkgs.kitty}/bin/kitty";

      floating.modifier = "Mod4 normal";

      output.${config.output} = {
        mode = "${config.display}";
        scale = "1";
      };
      defaultWorkspace = "workspace number 1";
      bars = [];

      input = {
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
          click_method = "clickfinger";
        };
      };

      keybindings = {
        "${mod}+q" = "kill";
        "${mod}+Shift+r" = "reload";
        "${mod}+Shift+e" = "exec swaymsg exit";

        "${mod}+Return" = "exec ${pkgs.kitty}/bin/kitty";
        "${mod}+space" = "exec ${pkgs.walker}/bin/walker";
        "${mod}+Shift+v" = "exec ${pkgs.cliphist}/bin/cliphist list | ${pkgs.wofi}/bin/wofi --dmenu | ${pkgs.cliphist}/bin/cliphist decode | ${pkgs.wl-clipboard}/bin/wl-copy";
        "${mod}+s" = "exec ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.wl-clipboard}/bin/wl-copy";
        "${mod}+Shift+s" = "exec ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\"";

        "--locked XF86AudioMute" = "exec pactl set-sink-mute @DEFAULT_SINK@ toggle";
        "--locked XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -5%";
        "--locked XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +5%";
        "--locked XF86AudioMicMute" = "exec pactl set-source-mute @DEFAULT_SOURCE@ toggle";

        "--locked XF86MonBrightnessUp" = "exec ${pkgs.brightnessctl}/bin/brightnessctl set +5%";
        "--locked XF86MonBrightnessDown" = "exec ${pkgs.brightnessctl}/bin/brightnessctl set 5%-";

        "${mod}+b" = "splith";
        "${mod}+v" = "splitv";
        "${mod}+e" = "layout toggle split";
        "${mod}+f" = "fullscreen";
        "${mod}+Shift+space" = "floating toggle";
        "${mod}+Tab" = "focus mode_toggle";
        "${mod}+a" = "focus parent";

        "${mod}+${left}" = "focus left";
        "${mod}+${down}" = "focus down";
        "${mod}+${up}" = "focus up";
        "${mod}+${right}" = "focus right";

        "${mod}+1" = "workspace number 1";
        "${mod}+2" = "workspace number 2";
        "${mod}+3" = "workspace number 3";
        "${mod}+4" = "workspace number 4";
        "${mod}+5" = "workspace number 5";
        "${mod}+6" = "workspace number 6";
        "${mod}+7" = "workspace number 7";
        "${mod}+8" = "workspace number 8";
        "${mod}+9" = "workspace number 9";
        "${mod}+0" = "workspace number 10";

        "${mod}+Shift+1" = "move container to workspace number 1";
        "${mod}+Shift+2" = "move container to workspace number 2";
        "${mod}+Shift+3" = "move container to workspace number 3";
        "${mod}+Shift+4" = "move container to workspace number 4";
        "${mod}+Shift+5" = "move container to workspace number 5";
        "${mod}+Shift+6" = "move container to workspace number 6";
        "${mod}+Shift+7" = "move container to workspace number 7";
        "${mod}+Shift+8" = "move container to workspace number 8";
        "${mod}+Shift+9" = "move container to workspace number 9";
        "${mod}+Shift+0" = "move container to workspace number 10";

        # ---- Modes ----
        "${mod}+r" = "mode resize";
        "${mod}+x" = "mode session";
      };
      modes = {
        resize = {
          Escape = "mode default";
          Return = "mode default";
          "${down}" = "resize grow height 15 px or 15 ppt";
          "${left}" = "resize shrink width 15 px or 15 ppt";
          "${right}" = "resize grow width 15 px or 15 ppt";
          "${up}" = "resize shrink height 15 px or 15 ppt";
        };
        session = {
          # Session = launch:
          # [h]ibernate [p]oweroff [r]eboot
          # [s]uspend [l]ockscreen log[o]ut
          Escape = "mode default";
          Return = "mode default";
          "h" = "exec systemctl hibernate, mode default";
          "p" = "exec systemctl poweroff, mode default";
          "r" = "exec systemctl reboot, mode default";
          "s" = "exec systemctl suspend, mode default";
          #"l" = "exec ${swaylock}/bin/swaylock, mode default";
          "o" = "exec swaymsg exit, mode default";
        };
      };
    };
  };
}
