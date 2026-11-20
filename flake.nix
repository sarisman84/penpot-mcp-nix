{
  description = "Penpot's local MCP server and plugin packaged for Nix";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      package = pkgs.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        default = package;
        penpot-mcp = package;
      };
      checks.${system}.smoke =
        pkgs.runCommand "penpot-mcp-smoke"
          {
            nativeBuildInputs = [
              package
              pkgs.python3
            ];
          }
          ''
            python ${./tests/smoke.py}
            touch "$out"
          '';
      overlays.default = final: _: { penpot-mcp = final.callPackage ./package.nix { }; };
      homeManagerModules.default = import ./modules/home-manager.nix;
      nixosModules.default = import ./modules/nixos.nix;
    };
}
