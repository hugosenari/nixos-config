{pkgs, ...}: 
let user = "hugo.sena";
in {
  users.groups.${user} = {};
  users.groups.docker.members = [ user ];
  nix.settings.trusted-users  = [ user ];
  users.users.${user}  = {
    enable       = true;
    createHome   = true;
    extraGroups  = [ "wheel" "networkmanager" "admin" "tss" "docker" ];
    group        = user;
    home         = "/home/${user}";
    isNormalUser = true;
    shell        = "${pkgs.fish}/bin/fish";
    initialPassword = user;
  };
}
