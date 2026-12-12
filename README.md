# floorp-flake

Floorp as a standalone flake, after `floorp-bin` was removed from nixpkgs
(NixOS/nixpkgs#594421). `package.nix` is the original nixpkgs package
(official binary release + `autoPatchelfHook`, wrapped with `wrapFirefox`).

This overlay is supposed to bring `floorp` and `floorp-bin` back.

⚠️: I build this for myself and it is still experimental. Feel free to use/copy/fork but should official floorp support be added back to nixpkgs or should i switch to another browser i will archive this flake. 

## Files

- `flake.nix` – packages `floorp-bin`, `floorp-bin-unwrapped`, `default` + `overlays.default`
- `package.nix` – package definition (taken from nixpkgs)
- `sources.json` – version, URLs and hashes (maintained by the update workflow)
- `.github/workflows/update.yml` – checks daily for a new release, verifies the tarballs against
  GitHub's signed release attestation (Floorp uses immutable releases), writes the hashes to
  `sources.json` and opens a PR

## Example: Using it in a system flake

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    floorp = {
      url = "github:T-Thurow/floorp-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, floorp, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        ({ pkgs, ... }: {
          nixpkgs.overlays = [ floorp.overlays.default ];
        })
      ];
    };
  };
}
```
