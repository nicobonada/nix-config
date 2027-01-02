{
  inputs,
  host,
  lib,
  ...
}:
let
  # Keybinds overlay Umbriel's built-ins. Unset chords stay.
  # One settings file per seat, so output sections live here. vrr is
  # oakhill only: seyruun's HDMI port blanks the VG258 if FreeSync is on.
  settings = lib.foldl' lib.recursiveUpdate { } [
    (import ./settings/general.nix { inherit host lib; })
    (import ./settings/input.nix)
    (import ./settings/layout.nix)
    (import ./settings/rules.nix { inherit host; })
    (import ./settings/keybinds.nix)
    (import ./settings/outputs.nix { vrr = host == "oakhill"; })
  ];
in
{
  imports = [ inputs.pollen.homeModules.umbriel ];

  programs.umbriel = {
    enable = true;
    inherit settings;
  };
}
