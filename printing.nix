# printing.nix - all utilities, drivers, and other files needed for printing at home

{
  config,
  pkgs,
  inputs,
  ...
}:
let
  wikiAndMermaidFilter = pkgs.writeText "wiki-and-mermaid.lua" ''
    local system = require 'pandoc.system'

    -- 1. Render ```mermaid blocks to cropped vector PDFs with attribute forwarding
    function CodeBlock(block)
      if block.classes:includes("mermaid") then
        return system.with_temporary_directory("mermaid", function(tmpdir)
          local infile = tmpdir .. "/diagram.mmd"
          local outfile = tmpdir .. "/diagram.pdf"

          local f = io.open(infile, "w")
          f:write(block.text)
          f:close()

          pandoc.pipe("mmdc", { "-i", infile, "-o", outfile }, "")

          local img_f = io.open(outfile, "rb")
          local img_data = img_f:read("*all")
          img_f:close()

          local fname = pandoc.sha1(block.text) .. ".pdf"
          pandoc.mediabag.insert(fname, "application/pdf", img_data)

          local caption_text = block.attributes.caption
          local img = pandoc.Image({}, fname)
          img.attributes = block.attributes
          img.attributes.caption = nil

          -- If a caption attribute is present, emit a proper Pandoc 3 Figure block
          if caption_text then
            local cap = pandoc.Caption({ pandoc.Plain({ pandoc.Str(caption_text) }) })
            return pandoc.Figure(pandoc.Plain({ img }), cap)
          end

          -- Otherwise center the uncaptioned diagram in place
          if FORMAT:match 'latex' then
            return {
              pandoc.RawBlock('latex', '\\begin{center}'),
              pandoc.Plain({ img }),
              pandoc.RawBlock('latex', '\\end{center}')
            }
          end

          return pandoc.Para({ img })
        end)
      end
    end

    -- 2. Replace standalone [TOC] or [[_TOC_]] paragraphs with LaTeX \tableofcontents
    function Para(el)
      local text = pandoc.utils.stringify(el)
      if text == "[TOC]" or text == "[[_TOC_]]" then
        return pandoc.RawBlock("latex", "\\tableofcontents")
      end
    end

    -- 3. Rewrite [[filename]] / [[Title|filename]] wiki-links to sibling .pdf links
    function Link(el)
      if el.title == "wikilink" or el.classes:includes("wikilink") then
        if not el.target:match("^https?://") and not el.target:match("%.%w+$") then
          el.target = el.target .. ".pdf"
        end
        return el
      end
    end
  '';

  md2pdf = pkgs.writeShellApplication {
    name = "md2pdf";
    runtimeInputs = [
      pkgs.pandoc
      pkgs.mermaid-cli
      (pkgs.texliveSmall.withPackages (
        ps: with ps; [
          extsizes
          bookman
          setspace
          geometry
          xcolor
          titlesec
          courier
          booktabs
          multirow
          fancyvrb
          framed
          fvextra
          upquote
          amsmath
          mathtools
          unicode-math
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
        ]
      ))
    ];
    text = ''
      INPUT_MD="''${1:?Usage: md2pdf <input.md> [extra pandoc args]}"
      OUTPUT_PDF="''${INPUT_MD%.md}.pdf"

      FONT_ARGS=(-V fontsize=14pt)
      for arg in "''${@:2}"; do
        if [[ "$arg" == fontsize=* ]]; then
          FONT_ARGS=()
          break
        fi
      done

      pandoc "$INPUT_MD" -o "$OUTPUT_PDF" \
        --from=markdown+wikilinks_title_before_pipe \
        --lua-filter="${wikiAndMermaidFilter}" \
        -V documentclass=extarticle \
        -V fontfamily=bookman \
        "''${FONT_ARGS[@]}" \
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
  environment.systemPackages = [
    inputs.duplex.packages.${pkgs.stdenv.hostPlatform.system}.default
    md2pdf
  ];

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };
}
