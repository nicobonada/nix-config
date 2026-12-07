{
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
    ./herdr.nix
    ./aven.nix
    ./opencode.nix
    ./media.nix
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
    #
    # Until this flake's nixpkgs carries NixOS/nixpkgs#596428: 1.0.171's
    # new updater cannot find `discord_desktop_core` unless
    # build_info.json disables it and names the local module root
    # (NixOS/nixpkgs#587050). Drop the override once the pin is past
    # commit 7bdf9f8.
    (discord.override {
      unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" \
              '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    })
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
    sgt-puzzles
    trilium-desktop
    zoom-us
    inputs.raiju-level.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
