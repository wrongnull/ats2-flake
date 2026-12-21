######
#
# Author: Shea Levy
# Authoremail: sheaATshealevyDOTcom
# Start time: April, 2015
#
######

# Adapted from nix/tarball.nix in ATS-Postiats for ats2-flake.
{ stdenv, ats1, gmp, autoconf, automake, src, version }:

stdenv.mkDerivation rec {
  name = "ATS2-Postiats-gmp-${version}.tgz";
  inherit src;

  nativeBuildInputs = [ autoconf automake ];
  buildInputs = [ gmp ];

  ATSHOME = "${ats1}/lib/ats-anairiats-${ats1.version}";
  ATSHOMERELOC = "ATS-${ats1.version}";

  configurePhase = ''
    runHook preConfigure
    export PATSHOME="$PWD"
    # The release template may still name the previous release.
    sed -i 's|^AC_INIT(\[ATS2/Postiats\], \[[^]]*\]|AC_INIT([ATS2/Postiats], [${version}]|' \
      doc/DISTRIB/ATS-Postiats/configure.ac
    export PATH="$PATSHOME/bin:$ATSHOME/bin:$PATH"
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    # Follow the upstream release build in .github/workflows/ci/ubuntu-build.sh.
    make -f Makefile_devl CC=gcc all
    make -C src CBOOTgmp
    make -C src/CBOOT/prelude
    make -C src/CBOOT/libc
    make -C src/CBOOT/libats
    make -C doc/DISTRIB atspackaging
    make -C doc/DISTRIB atspacktarzvcf_gmp
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mv "doc/DISTRIB/${name}" "$out"
    runHook postInstall
  '';
}
