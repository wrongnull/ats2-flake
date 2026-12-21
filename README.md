# ats2-flake

[Russian version](README.ru.md)

An independent Nix flake and overlay for [ATS2/Postiats](https://github.com/githwxi/ATS-Postiats). The compiler sources are not vendored or modified in the upstream repository.

| Attribute | Toolchain |
| --- | --- |
| `stable` (default) | The `ats2` release packaged by Nixpkgs (0.4.2 with this flake's lock file). |
| `git` | Builds the pinned `postiats` revision using the ATS1 bootstrap archive from that source tree. Includes the standard library from the same revision. |

Flake packages, apps, shells and checks currently target `x86_64-linux`. The overlay does not replace `pkgs.ats2`; it adds `pkgs.ats2Toolchains`. On other systems it only exposes `stable`, subject to Nixpkgs support.

## Use from a checkout

```sh
nix run .#stable -- --version
nix run .#git -- --version
nix build .#git

# Includes a C compiler and sets up the selected ATS2 toolchain.
nix develop .#git
patscc -DATS_MEMALLOC_LIBC -o hello tests/hello.dats -latslib
./hello
```

In a freshly initialized local repository, Nix only sees Git-tracked files when using `.`. Use `path:.#git` instead of `.#git` before adding the files to Git.

## Use the overlay in another flake

```nix
{
  inputs.ats2.url = "github:wrongnull/ats2-flake";
  inputs.nixpkgs.follows = "ats2/nixpkgs";

  outputs = { ats2, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ ats2.overlays.default ]; };
    in {
      devShells.${system}.default = (pkgs.mkShell.override { stdenv = pkgs.gcc13Stdenv; }) {
        nativeBuildInputs = [ pkgs.ats2Toolchains.git ];
      };
    };
}
```

The GitHub URL works once the repository is published. For local testing, use `path:/absolute/path/to/ats2-flake`. If a consumer uses its own Nixpkgs instead of following this input, `stable` comes from that Nixpkgs and the `git` build requires its `gcc13Stdenv`.

## Checks and updates

Run `nix flake check` to compile, link and run a test program with each toolchain. To update `git`, change `rev` in `inputs.postiats.url`, run `nix flake update postiats`, and rerun the checks. To test a local compiler checkout without changing the pin:

```sh
nix flake check --override-input postiats path:/absolute/path/to/ATS-Postiats
```

`git` means a pinned source snapshot, not an automatically updated nightly. There is no binary cache or historical release matrix yet.

## License

This flake is licensed under the [GNU General Public License, version 3](LICENSE). ATS2/Postiats and other dependencies retain their own licenses.
