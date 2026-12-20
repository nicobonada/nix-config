{
  custom,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./helium.nix
    ./cli.nix
    ./direnv.nix
    ./noctalia.nix
    ./umbriel
    ./luciole.nix
    ./kitty.nix
    ./aven.nix
    ./opencode.nix
    ./media.nix
    ./phone-audio.nix
    ./sonora.nix
    ./networking.nix
    ./nvim.nix
    ./service-clients.nix
    ./ssh.nix
    ./yubi.nix
    ./zathura.nix

    ./fish
    ./git
  ];

  programs.tuicr = {
    enable = true;
    # llm-agents 0.28.0 already links pkg-config/oniguruma/libgit2.
    # nixpkgs 0.28.0 on this pin fails without NixOS/nixpkgs@c805633.
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.tuicr;
    settings = {
      editor = "nvim";
      theme = "kanagawa-wave";
      # Opaque panels use nvim's kanagawa-wave background (sumiInk3).
      transparent_background = false;
    };
    themes.kanagawa-wave = ./tuicr-kanagawa-wave.toml;
  };

  home.packages = with pkgs; [
    # Wayland / session tooling
    qt6Packages.qt6ct
    app2unit
    satty
    slurp
    wayscriber
    wl-screenrec
    wl-clipboard-rs # neovim clipboard (providers.wl-copy)

    # Desktop apps & themes
    android-file-transfer
    anydesk
    bibata-cursors
    crawlTiles
    dconf-editor
    # Package only. programs.discord.enable pins settings.json in the
    # store; Discord replaces that symlink (window bounds) and the next
    # home switch fails. nixpkgs injects SKIP_HOST_UPDATE on launch.
    discord
    # Native Wayland Discord client by one of the Noctalia authors (not in
    # nixpkgs). Early development: no video calls, experimental screen
    # share, closes to tray.
    inputs.cressida.packages.${pkgs.stdenv.hostPlatform.system}.default
    # YouTube on the Soundcore. Not the default browser.
    firefox
    kdiff3
    kdePackages.kolourpaint
    papirus-icon-theme
    qview
    rustdesk-flutter
    scrcpy
    sgt-puzzles
    trilium-desktop
    zoom-us
    inputs.raiju-level.packages.${pkgs.stdenv.hostPlatform.system}.default
    # padctl daemon CLI (status/doctor/scan); service in services/padctl.nix.
    custom.padctl
  ];
}
