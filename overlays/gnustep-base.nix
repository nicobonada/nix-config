# gnustep-base 1.29.0 fails to configure with Clang 23 (its
# -fconstant-string-class probe now fails), breaking patool->unar
# in home. Mirrors nixpkgs#607236, merged to master 2026-12-25 but
# not yet in nixos-unstable (check: nixpkgs-track 607236). Drop
# this overlay once the locked nixpkgs passes it.
_final: prev: {
  gnustep-base = prev.gnustep-base.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      (prev.fetchpatch {
        url = "https://github.com/gnustep/libs-base/commit/bace6f54fd5fb882cb3adc79c87cc82d5c6d9c70.patch";
        hash = "sha256-+dYOpMulyB2A4O2yILrE0EhrerEmhmN1jY4xwgdxcYo=";
      })
      (prev.fetchpatch {
        url = "https://github.com/gnustep/libs-base/commit/4a61eee44f537e5f83f68d447c29a6e5b6e40fdc.patch";
        hash = "sha256-f3v4JxHnUnIoyfecXx4B051OKyWXLLpHrUZbP9N4WYI=";
      })
    ];
  });
}
