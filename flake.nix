{
  description = "dotfiles - multi-host NixOS + home-manager configs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    discord-nixpkgs.url = "github:nixos/nixpkgs/d2f67949798825fe853f7c5d0492b8bf016d3f88";
    chatgpt-nixpkgs.url = "github:nixos/nixpkgs/6ad374491221ae2f2a6c34944697e8158f736495";
    systems.url = "github:nix-systems/default-linux";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    terax = {
      url = "github:crynta/terax-ai";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lmstudio = {
      url = "github:Daaboulex/lmstudio-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    osu-nixos = {
      url = "github:afanetd/linux-osu-stable-installer-nixos";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.8.0";
  };

  outputs = {
    self,
    nixpkgs,
    systems,
    ...
  } @ inputs: let
    inherit (self) outputs;
    forEachSystem = f: nixpkgs.lib.genAttrs (import systems) (system: f pkgsFor.${system});
    pkgsFor = nixpkgs.lib.genAttrs (import systems) (
      system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }
    );
  in {
    homeManagerModules = import ./modules/home-manager;
    overlays = import ./overlays {inherit inputs outputs;};
   
    packages = forEachSystem (pkgs: import ./pkgs {inherit pkgs;});
    formatter = forEachSystem (pkgs: pkgs.alejandra);

    nixosConfigurations = {
      guava = nixpkgs.lib.nixosSystem {
        modules = [./hosts/guava];
        specialArgs = {inherit inputs outputs;};
      };

      rokakaka = nixpkgs.lib.nixosSystem {
        modules = [./hosts/rokakaka];
        specialArgs = {inherit inputs outputs;};
      };
    };
  };
}
