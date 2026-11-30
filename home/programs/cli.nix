{
  custom,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nix-index-database.homeModules.nix-index
  ];

  programs = {
    bashmount = {
      enable = true;
      extraConfig = # bash
        ''
          filemanager() {
              ( cd "$1" && ${lib.getExe pkgs.fish} )
          }
        '';
    };

    bat.enable = true;
    btop.enable = true;
    fastfetch.enable = true;
    nix-index.enable = true;
    nix-index-database.comma.enable = true;
    television.enable = true;
    vivid = {
      enable = true;
      # Bundled palette-relative theme: LS_COLORS emits plain ANSI codes
      # (di=34), so it follows kitty's active 16-color palette - which
      # Noctalia drives - without regenerating on theme changes.
      activeTheme = "ansi";
    };
    yazi.enable = true;
    yazi.shellWrapperName = "y";
    zoxide.enable = true;
  };

  home.packages = with pkgs; [
    # Push to cache.lab.bonada.ca (pull is nix.settings.extra-substituters).
    attic-client
    cowsay
    dua
    duf
    dux-gop
    erdtree
    fd
    htop
    inxi
    jq
    lazyjournal
    libqalculate
    lsof
    nix-tree
    nixpkgs-track
    pandoc
    patool
    perlPackages.FileMimeInfo
    procs
    ripgrep
    shellcheck
    systemctl-tui
    sysz
    tree
    typst

    custom.nix-pkgs-browse
  ];
}
