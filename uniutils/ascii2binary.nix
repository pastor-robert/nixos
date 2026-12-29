{ stdenv, fetchzip, lib, pkgs, ... }:
stdenv.mkDerivation {
  pname = "ascii2binary";
  version = "2.14";

  src = fetchzip { 
    url = "http://www.billposer.org/Software/Downloads/ascii2binary-2.14.tar.gz";
    sha256 = "sha256-OHZEzGtZoKog/JQ2qCpO0ZpEXd1d45Yii3O/veLQe0Q=";
  };
  # patches = [ ./uniutils-2.28.patch ];

  #postInstall = ''
  #wrapProgram $out/bin/utf8lookup \
  #  --prefix PATH : ${lib.makeBinPath [ pkgs.ascii2binary pkgs.iconv ]}:$out/bin
#'';
}
