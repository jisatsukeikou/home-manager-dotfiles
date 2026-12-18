{ ... }:
{
  xdg.configFile."uwsm/env-hyprland".text = ''
    # UWSM defaults to hyprland-, but KDE needs plasma-applications.menu.
    export XDG_MENU_PREFIX=plasma-

    export NVD_BACKEND=direct
    export GBM_BACKEND=nvidia-drm
    export NIXOS_OZONE_WL=1
    export XCURSOR_SIZE=32
    export GDK_SCALE=2
    export GDK_BACKEND=wayland
    export GTK_APPLICATION_PREFER_DARK_THEME=1
    export QT_QPA_PLATFORM=wayland
    export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
    export SDL_VIDEODRIVER=wayland
    export _JAVA_AWT_WM_NONREPARENTING=1
  '';
}
