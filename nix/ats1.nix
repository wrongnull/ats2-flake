# Based on nix/ats1.nix from ATS-Postiats (Bogdan Romanyuk, 2026).
{ stdenv, gmp, srcTree }:

stdenv.mkDerivation rec {
  pname = "ats";
  version = "0.2.12";
  # The upstream source tree vendors the ATS1 bootstrap release.
  src = srcTree + "/xassets/ATS1/ats-lang-anairiats-${version}.tgz";
  buildInputs = [ gmp ];
  buildFlags = [ "all_ngc" ];
  enableParallelBuilding = false;

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail 'contrib doc libats libc prelude' 'contrib doc libats libatsdoc libc prelude'
  '';

  postInstall = ''
    install -Dm644 -t "$out/lib/ats-anairiats-${version}/utils/atsdoc/HATS" \
      utils/atsdoc/HATS/*.hats
  '';
}
