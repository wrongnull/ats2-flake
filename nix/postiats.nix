{ lib, stdenv, callPackage, gmp, src }:

let
  version = lib.removeSuffix "\n" (builtins.readFile (src + "/VERSION"));
  ats1 = callPackage ./ats1.nix { inherit stdenv; srcTree = src; };
  tarball = callPackage ./tarball.nix { inherit src stdenv ats1 version; };
in
stdenv.mkDerivation {
  pname = "ats2-git";
  inherit version;
  src = tarball;

  buildInputs = [ gmp ];
  # The upstream Makefiles generate and move intermediate files in order.
  enableParallelBuilding = false;

  # The upstream packaging target omits these configure inputs.
  postPatch = ''
    cp ${src}/bin/{patscc,patsopt,myatscc}_env.sh.in bin/
  '';

  setupHook = builtins.toFile "ats2-setup-hook.sh" ''
    export PATSHOME=@out@/lib/ats2-postiats-@version@
    export PATSHOMERELOC="$PATSHOME"
  '';

  meta = {
    description = "ATS2/Postiats compiler built from a pinned Git revision";
    homepage = "https://www.ats-lang.org/";
    license = lib.licenses.gpl3Plus;
    mainProgram = "patsopt";
    platforms = [ "x86_64-linux" ];
  };
}
