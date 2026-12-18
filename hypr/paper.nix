{ ... }:
{
  services.hyprpaper = {
    enable = true;
    settings = {
      ipc = "on";
      splash = true;
      # splash_offset = 2.0;

      preload = [
        "~/Pictures/wallpaper.png"
      ];

      wallpaper = [
        {
          monitor = "DP-1";
          path = "~/Pictures/wallpaper.png";
        }
        {
          monitor = "DP-2";
          path = "~/Pictures/wallpaper.png";
        }
      ];
    };
  };
}
