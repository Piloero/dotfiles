{
  description = "The PiSystem flake ^_^";

  inputs = {
    # Pkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # WSL
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";

    # NUR 
    nur.url = "github:nix-community/NUR";

    # lxask
    lxask = {
      url = "github:arxhr007/lxask";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixos-wsl,
      nur,
      lxask,
    }@inputs:
    let
      system = "x86_64-linux";

      pkgs-stable = import nixpkgs {
        inherit system;
        config = { allowUnfree = true; };
        overlays = [ nur.overlays.default ];
      };

      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config = { allowUnfree = true; };
        overlays = [ nur.overlays.default ];
      };

      mkSystem = name:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ 
            ./systems/${name}/${name}.nix
            
            { nixpkgs.pkgs = pkgs-stable; }
          ];
          
          specialArgs = {
            inherit system pkgs-unstable inputs;
          };
        };
    in
    {
      formatter.${system} = pkgs-stable.nixfmt;

      packages.${system} = {
        codex = pkgs-unstable.callPackage ./packages/codex.nix { };
        t3code = pkgs-unstable.callPackage ./packages/t3code.nix { };
      };

      nixosConfigurations = {
        pluto      = mkSystem "pluto";
        uranus     = mkSystem "uranus";
        saturn     = mkSystem "saturn";
        busybeaver = mkSystem "busybeaver";
        voyager    = mkSystem "voyager";
      };
    };
}