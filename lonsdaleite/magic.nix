# magic.nix -- fixes, work-arounds, and other arcania
_: {

  # ----- MAGIC WORKAROUND FOR tap-to-click crash bug
  nixpkgs.overlays = [
    (_final: prev: {
      libinput = prev.libinput.overrideAttrs (_oldAttrs: rec {
        version = "1.32.0";
        src = prev.fetchFromGitLab {
          domain = "gitlab.freedesktop.org";
          owner = "libinput";
          repo = "libinput";
          rev = version;
          hash = "sha256-nPvnFqb/t+1IKbdDzmr5ht/BG2OAl1AJm1c24lBULoM=";
        };
      });
    })
  ];
  # ---------- end MAGIC
}
