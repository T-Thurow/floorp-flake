{
  description = "Floorp (binary release) as a standalone flake, after floorp-bin was removed from nixpkgs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      mkFloorp = pkgs: rec {
        floorp-bin-unwrapped = pkgs.callPackage ./package.nix { };
        floorp-bin = pkgs.wrapFirefox floorp-bin-unwrapped { pname = "floorp-bin"; };
      };
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          f = mkFloorp pkgs;
        in
        f // { default = f.floorp-bin; }
      );

      overlays.default = final: prev: rec {
        inherit (mkFloorp final) floorp-bin-unwrapped floorp-bin;
        floorp = floorp-bin;
      };

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
