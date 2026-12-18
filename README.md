Pastor Rob's NixOS configuration.

This is Rob's NixOS configuration. When complete, it will satisfy these requirements:

* Organization - Easy to read and easy to update.
* Multi-boot - Supports booting both with and without a desktop environment
* Multi-PC - supports all of Rob's PCs
* Multi-Arch - supports both x86_64 and arm64 PCs
* Shells - provides flakes for multiple programming environments
* HM-only - runs on NixOS and Debian, the latter with Home-Manager.

The current files support Rob's Thinkpad X1 Carbon.
* flake.nix - the root of the configuration
* flake.lock - versions
* configuration.nix - base config and networking
* desktop.nix - include if you want a DE, exclude if you want a console
* hardware-configuration.nix - Who knows? Its automatically generated
