{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    bubblewrap
    curl
    htop
    tree
    unzip
    wget
    zip
  ];
}
