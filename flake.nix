{
  description = "NixOS Master Flake";
  
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/master";

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    jotty = {
      url = "github:justanoobcoder/jotty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fcitx5-lotus = {
      url = "github:LotusInputMethod/fcitx5-lotus/dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zalo-for-linux = {
      url = "github:VN-Linux-Family/zalo-for-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    artcraft = {
      url = "github:Hy4ri/artcraft-flake";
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
          home-manager.users.datexe = import ./home.nix;
          home-manager.backupFileExtension = "backup";
        }
      ];
    };
  };
}
	
