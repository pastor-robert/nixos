_: {
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelParams = [
      "i915.enable_psr=0"
      "i915.enable_dc=0"
    ];
  };
}
