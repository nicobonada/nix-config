# Short-lived overlays for lock updates whose fixes are on nixpkgs
# master but not yet in the channel. One file per fix; delete file
# + entry when the locked nixpkgs passes the upstream PR. Wired
# into both pkgs instances: the flake's home pkgs (flake.nix) and
# the NixOS system pkgs (nixos/common/default.nix).
[
  (import ./hid-parser.nix)
  (import ./discogs-client.nix)
  (import ./gnustep-base.nix)
  (import ./television.nix)
]
