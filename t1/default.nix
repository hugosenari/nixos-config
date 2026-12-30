{
  imports = [
    ./hardware.nix
  ];

  virtualisation.docker.enable = true;
  services.k3s.enable = true;
}
