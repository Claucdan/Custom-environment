{ pkgs, ... }:

{
  time.timeZone = "Europe/Moscow";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  # Keep the current system generation and five previous generations.
  nix.gc = {
    automatic = true;
    dates = "daily";
    persistent = true;
    options = "";
  };
  systemd.services.nix-gc.preStart = ''
    ${pkgs.nix}/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +6
  '';

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 6;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;

  security.polkit.enable = true;
  services.openssh.enable = true;
}
