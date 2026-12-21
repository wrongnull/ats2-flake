{
  description = "ATS2/Postiats toolchains for Nix";

  inputs = {
    nixpkgs.url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1118975.2074cc672349/nixexprs.tar.zst";
    postiats = {
      url = "git+https://github.com/githwxi/ATS-Postiats.git?ref=refs/heads/master&rev=d073977002bec8adf3ae1e86cc60eed00a973386";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, postiats }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ self.overlays.default ]; };
      toolchains = pkgs.ats2Toolchains;
      shell = compiler: (pkgs.mkShell.override { stdenv = pkgs.gcc13Stdenv; }) {
        nativeBuildInputs = [ compiler ];
      };
      app = compiler: {
        type = "app";
        program = "${compiler}/bin/patsopt";
        meta.description = "Run the ATS2/Postiats compiler";
      };
      smokeTest = channel: compiler: pkgs.runCommandWith {
        name = "ats2-${channel}-smoke";
        stdenv = pkgs.gcc13Stdenv;
        derivationArgs.nativeBuildInputs = [ compiler ];
      } ''
        test -f "$PATSHOME/share/atspre_staload.hats"
        (unset PATSHOME PATSHOMERELOC; patsopt --version)
        cp ${./tests/hello.dats} hello.dats
        (unset PATSHOME PATSHOMERELOC; patscc -DATS_MEMALLOC_LIBC -o hello hello.dats -latslib)
        test "$(./hello)" = 'Hello from ATS2'
        touch "$out"
      '';
    in {
      overlays.default = final: prev: {
        ats2Toolchains = { stable = prev.ats2; } // final.lib.optionalAttrs
          (final.stdenv.buildPlatform.system == system && final.stdenv.hostPlatform.system == system) {
            git = final.callPackage ./nix/postiats.nix {
              src = postiats;
              stdenv = final.gcc13Stdenv;
            };
          };
      };

      packages.${system} = toolchains // { default = toolchains.stable; };
      apps.${system} = {
        default = app toolchains.stable;
        stable = app toolchains.stable;
        git = app toolchains.git;
      };
      devShells.${system} = {
        default = shell toolchains.stable;
        stable = shell toolchains.stable;
        git = shell toolchains.git;
      };
      checks.${system} = builtins.mapAttrs smokeTest toolchains;
    };
}
