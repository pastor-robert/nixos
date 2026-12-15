{ pkgs, ... }:

let
  md2pdf = pkgs.writeShellApplication {
    name = "md2pdf";
    runtimeInputs = [
      pkgs.pandoc
      (pkgs.texliveSmall.withPackages (ps: with ps; [
        # Your custom Pandoc variables & header-includes
        extsizes  # documentclass=extarticle
        bookman   # fontfamily=bookman
        setspace  # linestretch
        geometry  # margins & paper size
        xcolor    # linkcolor=NavyBlue
        titlesec  # header-includes
	courier

        # Tables (longtable, array, calc are already built into texliveSmall)
        booktabs
        multirow

        # Code blocks & syntax highlighting
        fancyvrb
        framed
        fvextra
        upquote

        # Math
        amsmath
        mathtools
        unicode-math

        # General Pandoc template defaults
        bookmark
        etoolbox
        footnotehyper
        hyperref
        lm
        mdwtools
        microtype
        parskip
        selnolig
        soul
        xurl
      ]))
    ];
    text = ''
      INPUT_MD="''${1:?Usage: md2pdf <input.md> [extra pandoc args]}"
      OUTPUT_PDF="''${INPUT_MD%.md}.pdf"

      pandoc "$INPUT_MD" -o "$OUTPUT_PDF" \
        -V documentclass=extarticle \
        -V fontfamily=bookman \
        -V fontsize=14pt \
        -V linestretch=1.25 \
        -V geometry="letterpaper,margin=0.5in" \
        -V colorlinks=true \
        -V linkcolor=NavyBlue \
        -V urlcolor=NavyBlue \
        -V header-includes='\usepackage{titlesec}
          \titleformat*{\section}{\Large\bfseries}
          \titleformat*{\subsection}{\large\bfseries}
          \titleformat*{\subsubsection}{\normalsize\bfseries}' \
        "''${@:2}"
    '';
  };

in
{
  # Add the script to the system-wide packages
  # environment.systemPackages = [ foo ];

  # OR, if using home-manager, add it to user packages
  home.packages = [ md2pdf ];
}
