{
  description = "A Nixvim configuration";

  inputs = {
    nixfigs-pkgs.url = "github:shymega/nixfigs-pkgs";
    nixpkgs.follows = "nixfigs-pkgs/nixpkgs";
    # Not followed: nixvim pins nixpkgs to a specific revision for
    # version-compatibility checks, and warns against overriding it.
    nixvim.url = "github:nix-community/nixvim";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: let
    inherit (inputs) self flake-parts nixvim;
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem = {system, ...}: let
        nixvimLib = nixvim.lib.${system};
        nixvim' = nixvim.legacyPackages.${system};
        nixvimModule = {
          inherit system; # or alternatively, set `pkgs`
          module = import ./config; # import the module directly
          extraSpecialArgs = {
          };
        };
        nvim = nixvim'.makeNixvimWithModule nixvimModule;
      in {
        checks = {
          # Run `nix flake check .` to verify that your config is not broken
          default = nixvimLib.check.mkTestDerivationFromNixvimModule nixvimModule;
        };

        packages = {
          # Lets you run `nix run .` to start nixvim
          default = self.packages.${system}.nvim;
          nvim = nvim;
        };
      };
    };
}
