{
  lib,
  helium,
  writeShellApplication,
}:
let
  # Bin-only: a full second Helium would collide on bin/helium and
  # helium.desktop. --class is the Wayland app-id; user-data-dir is the
  # Chromium singleton lock. Must fully quit Helium for flags to apply
  # (second launch reuses the process).
  mkProfile =
    {
      name,
      userDataDir,
    }:
    writeShellApplication {
      inherit name;
      text = ''
        exec ${lib.getExe helium} \
          --class=${name} \
          --user-data-dir="${userDataDir}" \
          --no-first-run \
          --no-default-browser-check \
          --enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,AcceleratedVideoEncoder,WaylandWindowDecorations \
          "$@"
      '';
    };
in
{
  # Default / work.
  helium-work = mkProfile {
    name = "helium-work";
    userDataDir = "$HOME/.local/share/helium-work";
  };

  # Personal (ASUS on oakhill).
  helium-personal = mkProfile {
    name = "helium-personal";
    userDataDir = "$HOME/.local/share/helium-personal";
  };

  # Separate history; not mixed with work or personal.
  helium-scratch = mkProfile {
    name = "helium-scratch";
    userDataDir = "$HOME/.local/share/helium-scratch";
  };
}
