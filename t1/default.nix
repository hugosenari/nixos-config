{pkgs, ...}: {
  imports = [
    ./hardware.nix
  ];
  environment.defaultPackages = [ pkgs.herdr-core ];
  virtualisation.docker.enable = true;
  services.k3s.enable = true;
}
