# discogs-client 2.10's dist name is python3-discogs-client, so the
# metadata check fails with pname "discogs-client" (beets dep;
# upstream nixpkgs#607333). Mirrors nixpkgs#607330, merged to master
# 2026-12-25 but not yet in nixos-unstable (check: nixpkgs-track
# 607330). Drop this overlay once the locked nixpkgs passes it.
#
# pkgs.beets is built from python3.pkgs.beets, a separate scope the
# python3Packages override does not reach, so rebuild beets from
# the fixed scope.
final: prev: {
  python3Packages = prev.python3Packages.overrideScope (
    _pyFinal: pyPrev: {
      discogs-client = pyPrev.discogs-client.overridePythonAttrs (_old: {
        pname = "python3-discogs-client";
      });
    }
  );
  beets = final.python3Packages.toPythonApplication final.python3Packages.beets;
}
