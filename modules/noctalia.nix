{ config, inputs, lib, pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.niri
  ];
   home-manager.users.alexandre = {
    imports = [
      inputs.noctalia.homeModules.default
    ];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      settings = { # This may also be a string or path to a .toml file.
        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Catppuccin";
        };
    recommendedServices.enable = true;
        wallpaper = {
          enabled = true;
          default.path = "home/alexandre/Pictures/wallpapers/IMG_2668.jpeg";
        };
      };
    };
  };
}
