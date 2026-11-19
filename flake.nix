{
  description = "NixOS Master Flake";
  
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/master";

    noctalia.url = "github:noctalia-dev/noctalia";

    # Nhánh cachix trỏ tới commit mới nhất đã build sẵn binary.
    # Không đặt inputs.umbriel.inputs.nixpkgs.follows để store path khớp cache.
    umbriel.url = "github:noctalia-dev/umbriel/cachix";

    jotty = {
  url = "github:justanoobcoder/jotty";
  inputs.nixpkgs.follows = "nixpkgs";
};
    fcitx5-lotus = {
      url = "github:LotusInputMethod/fcitx5-lotus";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel";
    };

    zalo-for-linux = {
      url = "github:VN-Linux-Family/zalo-for-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs: {
    nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix
        home-manager.nixosModules.default
        inputs.fcitx5-lotus.nixosModules.fcitx5-lotus
        inputs.zalo-for-linux.nixosModules.default
        {
          home-manager.users.nixos-user = import ./home.nix;
          home-manager.backupFileExtension = "backup";
        }
      ];
    };
  };
}
	
