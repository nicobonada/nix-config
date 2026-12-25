# hid-parser 0.1.0 (solaar dep) declares flit_core<4, but nixpkgs
# bumped flit-core to 4.2, breaking its wheel build. Pin its build
# backend to flit-core_3, as upstream nixpkgs#607160 does (still
# unmerged 2026-12-25; check with nixpkgs-track 607160). Drop once
# the locked nixpkgs passes it.
_final: prev: {
  python3Packages = prev.python3Packages.overrideScope (
    _pyFinal: pyPrev: {
      hid-parser = pyPrev.hid-parser.overridePythonAttrs (_old: {
        build-system = [ pyPrev.flit-core_3 ];
      });
    }
  );
}
