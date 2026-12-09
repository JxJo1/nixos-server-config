{
  description = "iMac 18,3 NixOS system flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    impermanence.url = "github:nix-community/impermanence";
  };
  outputs = 
     {  
       nixpkgs,
       nixpkgs-unstable,
       disko,
       impermanence, 
       ... 
     }@inputs: {
       nixosConfigurations.genma = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [ 
           disko.nixosModules.disko
           impermanence.nixosModules.impermanence
           ./configuration.nix 
           ./disko.nix
           ./hardware-configuration.nix
          ];
       };
     };
}




