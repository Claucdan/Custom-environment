{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    android-tools
    bubblewrap
    curl
    htop
    tree
    unzip
    wget
    zip
  ];
}
