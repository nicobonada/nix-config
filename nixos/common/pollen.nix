{ inputs, pkgs, ... }:
let
  pollen = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};

  # Pollen's session toml defaults to the stacking layout. It is the
  # including file, so it beats layout settings in config.toml (see
  # umbriel config_merge order); patch the shipped default to scrolling
  # instead. GUI changes still win: Settings saves them to
  # ~/.local/state/pollen/umbriel.toml, layered on top via --overrides.
  pollenSession = pollen.pollen-session.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      substituteInPlace $out/share/pollen-session/umbriel.toml \
        --replace-fail 'mode = "stacking"' 'mode = "scrolling"'
    '';
  });
in
{
  # Nixpkgs' programs.umbriel module (not Umbriel's own): Pollen's session
  # and portal packages must match its compositor build.
  programs.umbriel = {
    enable = true;
    package = pollen.umbriel;
    portalPackage = pollen.xdg-desktop-portal-umbriel;
  };

  environment.systemPackages = [
    pollenSession
    pollen.pollen-desktop
    pollen.pollen-settings
    pollen.pollen-greeter # Lock screen
    pollen.luciole
    pollen.pollen-calc
    pkgs.kitty # Terminal opened by Super + Return
    pkgs.gpu-screen-recorder # Pollen Recorder tile backend (probed on PATH)
  ];

  services.displayManager.sessionPackages = [ pollenSession ];
  systemd.packages = [ pollenSession ];

  xdg.portal = {
    configPackages = [ pollenSession ];
    extraPortals = [
      pollen.pollen-desktop
      pollen.luciole
    ];
    # Umbriel's portal covers ScreenCast/Screenshot/InputCapture; FileChooser
    # was GTK. Luciole ships luciole.portal; GTK stays fallback.
    config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
      "luciole"
      "gtk"
    ];
    # Pollen's portals.conf defaults to umbriel;gtk, neither of which
    # provides Secret, so oo7's portal would never be picked (pollen#17).
    config.umbriel."org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };

  # Passphrase prompts in Pollen windows.
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pollen.pinentry-pollen;
  };

  # pipewire (sound.nix), gvfs and udisks2 (default.nix) already enabled.
}
