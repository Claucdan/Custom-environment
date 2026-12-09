{ pkgs, ... }:

let
  # This revision exposes the overview actions to Hyprland 0.55 Lua bindings.
  hyprspace = pkgs.hyprlandPlugins.hyprspace.overrideAttrs {
    version = "0-unstable-2026-07-07";
    src = pkgs.fetchFromGitHub {
      owner = "KZDKM";
      repo = "Hyprspace";
      rev = "58ab0722a4a9da65fc54a65709c3165220ffde86";
      hash = "sha256-O+/GVgrGmsMw9gkE/KEpXyG2nzZ7yd6qBv2yK5OdFP8=";
    };
  };
in
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  programs.hyprlock.enable = true;

  environment.etc."hypr/plugins/libhyprspace.so".source = "${hyprspace}/lib/libhyprspace.so";

  services.udisks2.enable = true;
  services.gvfs.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.displayManager.sessionPackages = [ pkgs.hyprland ];

  programs.throne.enable = true;
  programs.throne.tunMode.enable = true;
}
