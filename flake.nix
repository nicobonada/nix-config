{
  description = "nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # Determinate Nix (stay on DetSys; not Lix/CppNix).
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # amd microcode
    ucodenix.url = "github:e-tho/ucodenix";

    # neovim
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Own nixpkgs pin so packages hit noctalia.cachix.org.
    # The module defaults to pkgs.noctalia; we set package to this flake's
    # output.
    noctalia.url = "github:noctalia-dev/noctalia";

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Own nixpkgs pin (wlroots 0.20 + nested xdg-desktop-portal-umbriel).
    umbriel.url = "git+https://github.com/noctalia-dev/umbriel";

    # Own nixpkgs pin (gdk-pixbuf 2.44.6 + glycin).
    luciole.url = "github:noctalia-dev/luciole";

    # Own nixpkgs pin so the binary hits sonora.cachix.org (crane build
    # on a rust-overlay toolchain pinned by the sonora flake itself).
    # `stable` tracks the latest release, not main.
    sonora.url = "github:sonorahq/sonora/stable";

    # Author's home-manager module. nixpkgs has the package;
    # the module is why this input exists.
    wayland-pipewire-idle-inhibit = {
      url = "github:rafaelrc7/wayland-pipewire-idle-inhibit";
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

    # HID gamepad remapper daemon. Presents the Raiju V3 Pro to games as
    # a virtual Sony DualSense (touchpad click included); see
    # home/services/padctl.nix. Package only: no module, service, udev
    # rules, or device configs in their flake output.
    padctl = {
      url = "github:BANANASJIM/padctl";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Native Wayland Discord client by one of the Noctalia authors. Not in
    # nixpkgs. Deliberately keeps its own nixpkgs pin: this is a large C++
    # build with no binary cache, and following ours would rebuild it on
    # every lock bump.
    cressida = {
      url = "github:Ly-sec/Cressida";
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
      };
      custom = import ./pkgs {
        inherit pkgs;
        padctlUpstream = inputs.padctl.packages.${system}.default;
        padctlSrc = inputs.padctl.outPath;
      };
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
