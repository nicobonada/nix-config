# television 0.15.9's build script derives the man page path from
# OUT_DIR ancestors (nth(4)/assets/tv.1). Cargo's new OUT_DIR depth
# puts tv.1 at target/<triple>/release/assets/tv.1, but the package
# postInstall expects target/<triple>/assets/tv.1, so installPhase
# fails with "cannot stat .../assets/tv.1". Rewrite the path in
# postInstall. No upstream nixpkgs fix yet (2026-12-25); drop when
# the package handles the new OUT_DIR depth.
_final: prev: {
  television = prev.television.overrideAttrs (old: {
    postInstall =
      builtins.replaceStrings
        [
          "target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1"
        ]
        [
          "target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/release/assets/tv.1"
        ]
        old.postInstall;
  });
}
