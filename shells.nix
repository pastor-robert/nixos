# shells.nix - any dev or special purpose shell goes in here
{ pkgs }:
let
  pureSafeHook = ''
    export USER=''${USER:-$(id -un)}
    export HOME=''${HOME:-/home/$USER}
    export TERM=xterm
    export LANG=''${LANG:-en_US.UTF-8}
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_DATA_HOME="$HOME/.local/share"
    export XDG_CACHE_HOME="$HOME/.cache"
  '';
  # I can't code without these, regardless of language
  commonPackages = with pkgs; [
    git
    vim
    claude-code
  ];

  # Items for the default shell
  defaultBuildInputs = with pkgs; [ ];

  # Linux kernel C build
  kernelNoRustBuildInputs = with pkgs; [
    bc
    bison
    flex
    ncurses
    openssl
    elfutils
    gcc
    gnumake
    zlib.dev
    pkg-config
  ];

  # Linux kernel C + Rust build
  kernelBuildInputs =
    with pkgs;
    [
      rustc
      rust-bindgen
      rustfmt
      clippy
    ]
    ++ kernelNoRustBuildInputs;

  # Nix/Nixos/home-manager
  nixBuildInputs = with pkgs; [
    nixd # language server (better than nil for NixOS/HM options)
    nixfmt # official formatter (RFC 166 style)
    statix # linter: catches anti-patterns
    deadnix # finds unused bindings/arguments
    nix-tree # browse closure dependencies interactively
    nvd # diff two system generations: nvd diff /run/current-system result
    nix-output-monitor # nom: readable build output, `nom build`
    nix-diff # why two derivations differ
  ];
in
{
  default = pkgs.mkShellNoCC {
    buildInputs = defaultBuildInputs;
    shellHook = pureSafeHook + ''
      echo Welcome to the develop shell
      export PS1="[develop] $PS1"
    '';
    packages = commonPackages;
  };

  kernel = pkgs.mkShellNoCC {
    nativeBuildInputs = kernelBuildInputs;
    packages = commonPackages;
    buildInputs = [ pkgs.zlib ];
    RUST_LIB_SRC = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
    shellHook = pureSafeHook + ''
      echo Welcome to the kernel shell
      export PS1="[kernel] $PS1"
    '';
  };

  kernelNoRust = pkgs.mkShellNoCC {
    nativeBuildInputs = kernelNoRustBuildInputs;
    packages = commonPackages;
    shellHook = pureSafeHook + ''
      echo Welcome to the rust-free kernel shell
      export PS1="[kernelNoRust] $PS1"
    '';
  };

  llm = pkgs.mkShellNoCC {
    buildInputs = [
      (pkgs.llm.withPlugins {
        llm-git = true;
        llm-gemini = true;
        llm-cmd = true;
      })
    ];
    packages = commonPackages;
    shellHook = pureSafeHook + ''
      echo Welcome to the llm shell
      export PS1="[llm] $PS1"
    '';
  };

  buildroot =
    let
      my-fhs = pkgs.buildFHSEnv {
        name = "my-fhs";
        targetPkgs = _: [
          pkgs.which
          pkgs.file
        ];
        runScript = "";
        profile = ''
          export MY_FHS_VAR="inside FHS env"
        '';
      };
    in
    pkgs.mkShell {
      buildInputs = with pkgs; [
        gnumake
        binutils
        gcc
        patch
        gzip
        bzip2
        perl
        gnutar
        cpio
        unzip
        rsync
        bc
        findutils
        wget
        python3
        ncurses
        pkg-config
        git
        diffutils
        gawk
        bash
      ];
      packages = commonPackages;

      shellHook = pureSafeHook + ''
        echo "Entering FHS environment"
        ${my-fhs}/bin/my-fhs || true
      '';
      profile = ''
        export PS1="[buildroot] $PS1"
      '';
    };

  python = pkgs.mkShell {
    buildInputs = with pkgs; [
      python3
      python3Packages.pip
    ];
    packages = commonPackages;
    shellHook = pureSafeHook + ''
      echo Welcome to the Python shell
      [ ! -d .venv ] && python -m venv .venv
      source .venv/bin/activate
      export PS1="[python] $PS1"
    '';
  };

  nix = pkgs.mkShell {
    buildInputs = nixBuildInputs;
    packages = commonPackages;
    shellHook = pureSafeHook + ''
      echo Welcome to the Nix Dev shell
      export PS1="[Nix] $PS1"
    '';
  };
}
