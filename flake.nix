{
  description = "Container images, built reproducibly with Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      imageNames = builtins.attrNames
        (pkgs.lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./images));
      images = pkgs.lib.genAttrs imageNames
        (name: import (./images + "/${name}") { inherit pkgs; });
    in
    {
      packages.${system} = images;

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.skopeo ];
      };
    };
}
