{
  description = "nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # Determinate Nix (stay on DetSys; not Lix/CppNix).
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";

    # Nix cache route optimizer: local proxy fronting all substituters
    # except FlakeHub (module + settings in nixos/common/ncro.nix).
    ncro = {
      url = "github:manic-systems/ncro";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # amd microcode
    ucodenix.url = "github:e-tho/ucodenix";

    # CachyOS kernel. The release branch is the latest build Hydra has
    # pushed to the lantian binary cache; do not add nixpkgs.follows —
    # the pinned overlay in nixos/common/cachyos-kernel.nix needs this
    # flake's own nixpkgs pin for cache hits.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # neovim
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pollen desktop (umbriel + shell + luciole). Pre-release, no binary
    # cache: builds locally on first switch. Follows nixpkgs per upstream
    # install doc; compositor comes from nixpkgs' programs.umbriel module.
    pollen = {
      url = "github:noctalia-dev/pollen";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Own nixpkgs pin (wlroots 0.20 + nested xdg-desktop-portal-umbriel).
    umbriel.url = "git+https://github.com/noctalia-dev/umbriel";

    # Own nixpkgs pin so the binary hits sonora.cachix.org (crane build
    # on a rust-overlay toolchain pinned by the sonora flake itself).
    # `stable` tracks the latest release, not main.
    sonora.url = "github:sonorahq/sonora/stable";

    # Author's home-manager module. nixpkgs has the package;
    # the module is why this input exists. Pinned to the fork rev
    # carrying PR #36 (ScreenSaver re-inhibit) + link-state fix;
    # bump deliberately once upstream merges.
    wayland-pipewire-idle-inhibit = {
      url = "github:nicobonada/wayland-pipewire-idle-inhibit/162e6f043d80844882b43f39892edf167d2eb1ec";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # OpenCode 2 TUI + aven. Do not follow nixpkgs: their binaries use
    # their own toolchain.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # SDL battery reading for the Raiju V3 Pro (public).
    raiju-level = {
      url = "github:nicobonada/raiju-level";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    crawl-flake = {
      url = "github:nicobonada/crawl-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # oakhill disk layout (nixos/oakhill/disks.nix). Description + mounts only —
    # do not run the disko destroy/format CLI against the live pool.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko-zfs = {
      url = "github:numtide/disko-zfs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.disko.follows = "disko";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        # Short-lived home-pkgs workarounds (see overlays/).
        overlays = import ./overlays;
      };
      custom = import ./pkgs { inherit pkgs; };
    in
    {
      nixosConfigurations = {
        oakhill = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs custom;
          };
          modules = [ ./nixos/oakhill/configuration.nix ];
        };

        seyruun = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs custom;
          };
          modules = [ ./nixos/seyruun/configuration.nix ];
        };
      };

      # One home closure per seat. Host-specific settings read `host`
      # at build time (monitors, Helium autostart, Steam tray).
      homeConfigurations =
        let
          mkHome =
            host:
            home-manager.lib.homeManagerConfiguration {
              # Instantiate pkgs with allowUnfree so home.nix’s unfree packages work —
              # legacyPackages ignores module nixpkgs.config.
              inherit pkgs;
              extraSpecialArgs = {
                inherit inputs host custom;
              };
              modules = [ ./home/nico.nix ];
            };
        in
        {
          "nico@oakhill" = mkHome "oakhill";
          "nico@seyruun" = mkHome "seyruun";
        };
    };
}
