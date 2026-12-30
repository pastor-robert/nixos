{
  stdenv,
  fetchzip,
  lib,
  pkgs,
  ...
}:
let
  ascii2binary = pkgs.callPackage ./ascii2binary.nix { };
in
stdenv.mkDerivation {
  pname = "uniutils";
  version = "2.28";
  nativeBuildInputs = [ pkgs.makeWrapper ];

  src = fetchzip {
    url = "http://billposer.org/Software/Downloads/uniutils-2.28.tar.gz";
    sha256 = "sha256-GyBbkld1t7O+RRSYZThWtiNWIxe9IFgHghI34DQJYKc=";
  };
  patches = [ ./uniutils-2.28.patch ];

  postInstall = ''
    wrapProgram $out/bin/utf8lookup \
      --prefix PATH : ${
        lib.makeBinPath [
          ascii2binary
          pkgs.iconv
        ]
      }:$out/bin
  '';
}
