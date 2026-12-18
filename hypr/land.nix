{ config, lib, pkgs, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # NixOS starts Hyprland through UWSM, which owns the session targets.
    systemd.enable = false;
    package = null;
    portalPackage = null;

    xwayland = {
      enable = true;
    };

    settings = {
      config = {
        general = {
          gaps_in = 4;
          gaps_out = 8;
          border_size = 3;
          col.active_border = "rgba(a1cbe4ff)";
          col.inactive_border = "rgba(5f7b91cc)";
        };

        decoration = {
          rounding = 10;
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
          };
          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
          };
        };

        input = {
          kb_layout = "us,ru";
          kb_options = "grp:ctrl_space_toggle,grp_led:scroll,compose:ralt";
          follow_mouse = 1;
          accel_profile = "flat";
          sensitivity = 0;
        };

        animations.enabled = true;
        dwindle.preserve_split = true;
        xwayland.force_zero_scaling = true;
        misc.focus_on_activate = true;
      };

      monitor = [
        { output = "DP-1"; mode = "preferred"; position = "0x0"; scale = "auto"; }
        { output = "DP-2"; mode = "preferred"; position = "2560x0"; scale = "auto"; }
      ];

      workspace_rule = { workspace = "1"; layout = "monocle"; };
      window_rule = [
        {
          name = "Firefox";
          match = {
            class = "firefox";
          };
          workspace = "2";
        }
        {
          name = "Video";
          match = {
            class = "mpv";
          };
          float = true;
          size = "800 600";
          workspace = "3";
        }
        {
          name = "Amnezia";
          match = {
            class = "AmneziaVPN";
          };
          float = true;
        }
        {
          name = "Work";
          match = {
            class = "^(chromium-browser|zulip)$";
          };
          workspace = "4";
        }
        {
          name = "idle-inhibit-fullscreen";
          match = {
            class = ".*";
          };
          idle_inhibit = "fullscreen";
        }
      ];

      curve._args = [
        "myBezier"
        { type = "bezier"; points = [ [ 0.05 0.9 ] [ 0.1 1.05 ] ]; }
      ];
      animation = [
        { leaf = "windows"; enabled = true; speed = 7; bezier = "myBezier"; }
        { leaf = "windowsOut"; enabled = true; speed = 7; bezier = "default"; style = "popin 80%"; }
        { leaf = "border"; enabled = true; speed = 10; bezier = "default"; }
        { leaf = "borderangle"; enabled = true; speed = 8; bezier = "default"; }
        { leaf = "fade"; enabled = true; speed = 7; bezier = "default"; }
        { leaf = "workspaces"; enabled = true; speed = 6; bezier = "default"; style = "slidevert"; }
        { leaf = "specialWorkspace"; enabled = true; speed = 6; bezier = "default"; style = "fade"; }
      ];

      env = lib.mapAttrsToList (name: value: { _args = [ name value ]; }) {
        NVD_BACKEND = "direct";
        NIXOS_OZONE_WL = "1";
        GDK_SCALE = "2";
        XCURSOR_SIZE = "32";
        _JAVA_AWT_WM_NONREPARENTING = "1";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        QT_QPA_PLATFORM = "wayland";
        QT_QPA_PLATFORMTHEME = "kde";
        SDL_VIDEODRIVER = "wayland";
        GDK_BACKEND = "wayland";
        LIBVA_DRIVER_NAME = "nvidia";
        XDG_SESSION_TYPE = "wayland";
        XDG_SESSION_DESKTOP = "Hyprland";
        XDG_CURRENT_DESKTOP = "Hyprland";
        XDG_MENU_PREFIX = "plasma-";
        GBM_BACKEND = "nvidia-drm";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        ANDROID_JAVA_HOME = pkgs.jdk.home;
        ANDROID_HOME = "${config.home.homeDirectory}/.androidsdk";
        GTK_APPLICATION_PREFER_DARK_THEME = "1";
      };

      on._args = [
        "hyprland.start"
        (lib.generators.mkLuaInline ''
          function()
            hl.exec_cmd("command -v cliphist >/dev/null && ${pkgs.wl-clipboard}/bin/wl-paste --type text --watch cliphist store")
            hl.exec_cmd("command -v cliphist >/dev/null && ${pkgs.wl-clipboard}/bin/wl-paste --type image --watch cliphist store")
            hl.exec_cmd("command -v gnome-keyring-daemon >/dev/null && gnome-keyring-daemon --start --components=secrets,ssh,gpg,pkcs11")
            hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_MENU_PREFIX")
            hl.exec_cmd("systemctl --user start hyprpolkitagent")
          end
        '')
      ];

      bind = with lib.generators; [
        { _args = [ "SUPER + RETURN" (mkLuaInline ''hl.dsp.exec_cmd("wezterm")'') ]; }
        { _args = [ "SUPER + C" (mkLuaInline "hl.dsp.window.close()") ]; }
        { _args = [ "SUPER + SHIFT + C" (mkLuaInline "hl.dsp.window.kill()") ]; }
        { _args = [ "SUPER + M" (mkLuaInline "hl.dsp.exit()") ]; }
        { _args = [ "SUPER + E" (mkLuaInline ''hl.dsp.exec_cmd("dolphin")'') ]; }
        { _args = [ "SUPER + PRINT" (mkLuaInline ''hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]])'') ]; }
        { _args = [ "SUPER + Q" (mkLuaInline "hl.dsp.reload_config()") ]; }
        { _args = [ "SUPER + V" (mkLuaInline ''hl.dsp.window.float({ action = "toggle" })'') ]; }
        { _args = [ "SUPER + R" (mkLuaInline ''hl.dsp.exec_cmd("rofi -show drun")'') ]; }
        { _args = [ "SUPER + L" (mkLuaInline ''hl.dsp.exec_cmd("hyprlock")'') ]; }
        { _args = [ "SUPER + F" (mkLuaInline "hl.dsp.window.fullscreen()") ]; }
        { _args = [ "SUPER + SHIFT + F" (mkLuaInline ''hl.dsp.window.fullscreen({ mode = "maximized" })'') ]; }
        { _args = [ "SUPER + P" (mkLuaInline "hl.dsp.window.pseudo()") ]; }

        # Move focus
        { _args = [ "SUPER + left" (mkLuaInline ''hl.dsp.focus({ direction = "left" })'') ]; }
        { _args = [ "SUPER + right" (mkLuaInline ''hl.dsp.focus({ direction = "right" })'') ]; }
        { _args = [ "SUPER + up" (mkLuaInline ''hl.dsp.focus({ direction = "up" })'') ]; }
        { _args = [ "SUPER + down" (mkLuaInline ''hl.dsp.focus({ direction = "down" })'') ]; }

        # Layout and groups
        { _args = [ "SUPER + Tab" (mkLuaInline "hl.dsp.window.swap({ next = true })") ]; }
        { _args = [ "SUPER + X" (mkLuaInline ''hl.dsp.layout("togglesplit")'') ]; }
        { _args = [ "SUPER + SHIFT + X" (mkLuaInline ''hl.dsp.layout("swapsplit")'') ]; }
        { _args = [ "SUPER + G" (mkLuaInline "hl.dsp.group.toggle()") ]; }
        { _args = [ "SUPER + K" (mkLuaInline "hl.dsp.group.next()") ]; }
        { _args = [ "SUPER + SHIFT + K" (mkLuaInline "hl.dsp.group.prev()") ]; }
        { _args = [ "SUPER + J" (mkLuaInline "hl.dsp.window.cycle_next({ tiled = true })") ]; }
        { _args = [ "SUPER + SHIFT + J" (mkLuaInline "hl.dsp.window.cycle_next({ next = false, tiled = true })") ]; }

        # Switch workspace or move the active window there with Shift
        { _args = [ "SUPER + 1" (mkLuaInline "hl.dsp.focus({ workspace = 1 })") ]; }
        { _args = [ "SUPER + SHIFT + 1" (mkLuaInline "hl.dsp.window.move({ workspace = 1 })") ]; }
        { _args = [ "SUPER + 2" (mkLuaInline "hl.dsp.focus({ workspace = 2 })") ]; }
        { _args = [ "SUPER + SHIFT + 2" (mkLuaInline "hl.dsp.window.move({ workspace = 2 })") ]; }
        { _args = [ "SUPER + 3" (mkLuaInline "hl.dsp.focus({ workspace = 3 })") ]; }
        { _args = [ "SUPER + SHIFT + 3" (mkLuaInline "hl.dsp.window.move({ workspace = 3 })") ]; }
        { _args = [ "SUPER + 4" (mkLuaInline "hl.dsp.focus({ workspace = 4 })") ]; }
        { _args = [ "SUPER + SHIFT + 4" (mkLuaInline "hl.dsp.window.move({ workspace = 4 })") ]; }
        { _args = [ "SUPER + 5" (mkLuaInline "hl.dsp.focus({ workspace = 5 })") ]; }
        { _args = [ "SUPER + SHIFT + 5" (mkLuaInline "hl.dsp.window.move({ workspace = 5 })") ]; }
        { _args = [ "SUPER + 6" (mkLuaInline "hl.dsp.focus({ workspace = 6 })") ]; }
        { _args = [ "SUPER + SHIFT + 6" (mkLuaInline "hl.dsp.window.move({ workspace = 6 })") ]; }
        { _args = [ "SUPER + 7" (mkLuaInline "hl.dsp.focus({ workspace = 7 })") ]; }
        { _args = [ "SUPER + SHIFT + 7" (mkLuaInline "hl.dsp.window.move({ workspace = 7 })") ]; }
        { _args = [ "SUPER + 8" (mkLuaInline "hl.dsp.focus({ workspace = 8 })") ]; }
        { _args = [ "SUPER + SHIFT + 8" (mkLuaInline "hl.dsp.window.move({ workspace = 8 })") ]; }
        { _args = [ "SUPER + 9" (mkLuaInline "hl.dsp.focus({ workspace = 9 })") ]; }
        { _args = [ "SUPER + SHIFT + 9" (mkLuaInline "hl.dsp.window.move({ workspace = 9 })") ]; }
        { _args = [ "SUPER + 0" (mkLuaInline "hl.dsp.focus({ workspace = 10 })") ]; }
        { _args = [ "SUPER + SHIFT + 0" (mkLuaInline "hl.dsp.window.move({ workspace = 10 })") ]; }

        { _args = [ "SUPER + S" (mkLuaInline ''hl.dsp.workspace.toggle_special("magic")'') ]; }
        { _args = [ "SUPER + SHIFT + S" (mkLuaInline ''hl.dsp.window.move({ workspace = "special:magic" })'') ]; }
        { _args = [ "SUPER + mouse_down" (mkLuaInline ''hl.dsp.focus({ workspace = "e+1" })'') ]; }
        { _args = [ "SUPER + mouse_up" (mkLuaInline ''hl.dsp.focus({ workspace = "e-1" })'') ]; }
        { _args = [ "SUPER + ALT + left" (mkLuaInline ''hl.dsp.workspace.move({ monitor = "l" })'') ]; }
        { _args = [ "SUPER + ALT + right" (mkLuaInline ''hl.dsp.workspace.move({ monitor = "r" })'') ]; }

        { _args = [ "SUPER + mouse:272" (mkLuaInline "hl.dsp.window.drag()") { mouse = true; } ]; }
        { _args = [ "SUPER + mouse:273" (mkLuaInline "hl.dsp.window.resize()") { mouse = true; } ]; }
        { _args = [ "SUPER + ALT + mouse:272" (mkLuaInline "hl.dsp.window.resize()") { mouse = true; } ]; }
      ];
    };
  };
}
