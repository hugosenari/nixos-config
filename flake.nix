{
  description = "Hugosenari Hosts";
  inputs.os-wsl.url = "github:nix-community/NixOS-WSL/main";
  inputs.v26_11.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.h26_11.url = "github:nix-community/home-manager/release-26.11";
  inputs.h26_11.inputs.nixpkgs.follows = "v26_11";

  outputs = inputs: rec {
    # user home-manager cfg
    homeModules.I.imports   = [ ./hugosenari/home-manager ];
    homeModules.D.imports   = [ homeModules.I ./hugosenari/home-manager/desktop.nix ];
    homeConfigurations.hs   = lib.hm "26.11" ./hugo.sena/home-manager.nix;

    # user cfg
    nixosModules.me.imports = [ ./hugosenari ];
    nixosModules.hs.imports = [ ./hugo.sena  ];

    # nixos cfg
    nixosModules.os.imports = [ ./base.nix ./networking.nix ./nix.nix ];

    # nixos desktop cfg
    nixosModules.de.imports = [ ./desktop.nix ];

    # nixos machines cfg
    nixosModules.t1.imports = [ nixosModules.os nixosModules.me nixosModules.hs ./t1];
    nixosModules.ws.imports = [ nixosModules.os nixosModules.me inputs.os-wsl.nixosModules.default ./wsl.nix ];
    
    # nixos machines entry points (used by nixos-rebuild command)
    nixosConfigurations.t1  = lib.os "26.11" nixosModules.t1 homeModules.I;
    nixosConfigurations.ws  = lib.os "26.11" nixosModules.ws homeModules.D;

    lib.os = version: cfg: hm-cfg: inputs."v${lib.v2i version}".lib.nixosSystem {
      system  = "x86_64-linux";
      specialArgs.inputs  = inputs;
      modules = [
        { system.stateVersion = version; }
        cfg
      	inputs."h${lib.v2i version}".nixosModules.home-manager
        { home-manager.users.hugosenari  = hm-cfg; }
        { home-manager.users."hugo.sena" = hm-cfg; }
      ];
    };
    lib.v2i = version: builtins.replaceStrings ["."] ["_"] version; 
    lib.hm  = version: cfg: inputs."h${lib.v2i version}".lib.homeManagerConfiguration {
      pkgs = inputs."v${lib.v2i version}".legacyPackages.x86_64-linux;
      modules = [ cfg ];
      extraSpecialArgs.inputs  = inputs;
    };
  };
}
