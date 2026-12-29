# virt.nix - all utilities, drivers, and other files needed for virtualisation
{
  config,
  pkgs,
  inputs,
  programs,
  users,
  ...
}:
{
  virtualisation = {
    docker.enable = true;
    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true;
      };
    };
    spiceUSBRedirection.enable = true;
  };
  programs.virt-manager.enable = true;
  users.users.rob.extraGroups = [
    "incus-admin"
    "incus"
    "podman"
    "docker"
    "libvirtd"
    "kvm"
  ];
}
