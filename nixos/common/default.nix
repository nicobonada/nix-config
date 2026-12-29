{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./adb.nix
    ./amd-cpu.nix
    ./amd-gpu.nix
    ./cachyos-kernel.nix
    ./avahi.nix
    ./bluetooth.nix
    ./gaming.nix
    ./greeter.nix
    ./lab-ca.nix
    ./onepassword.nix
    ./printing.nix
    ./sound.nix
    ./yubi.nix
    ./oo7.nix
    ./royal-kludge.nix
    ./solaar.nix
    ./ssh.nix
    ./umbriel.nix
    ./uwsm.nix

    inputs.determinate.nixosModules.default
  ];

  nix = {
    # Only nixpkgs: <nixpkgs> and `nix flake` lookups. Other flake
    # inputs stay out of the registry.
    registry.nixpkgs.flake = inputs.nixpkgs;

    settings = {
      nix-path = [ "nixpkgs=${config.nix.registry.nixpkgs.to.path}" ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      # Live GC roots keep their build-time closure (gcc, -dev outputs)
      # so flake rebuilds do not re-substitute the toolchain after GC.
      keep-outputs = true;

      trusted-users = [
        "root"
        "@wheel"
      ];

      # Lab Attic is public-pull. Push with `attic push lab <path>`.
      extra-substituters = [
        "https://cache.numtide.com"
        "https://noctalia.cachix.org"
        "https://sonora.cachix.org"
        "https://cache.lab.bonada.ca/lab"
        "https://cache.lantian.pub/lantian"
      ];

      # Sandboxed builds (crawl `nix run`, etc.) can reuse C++ objects.
      extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
        "lab:gmMRlAWDdgUZ0ksKcNpW6WfitoaEoXhYKUArA7Bg/Vc="
        # CachyOS kernels from xddxdd/nix-cachyos-kernel (Hydra/Attic).
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      ];
    };
  };

  # Shared by oakhill + seyruun (host-specific bits stay in configuration.nix).
  nixpkgs.config.allowUnfree = true;
  # Short-lived overlays for lock updates (see ../../overlays/).
  nixpkgs.overlays = import ../../overlays;
  time.timeZone = "America/Argentina/Mendoza";
  networking.networkmanager = {
    enable = true;
    # resolved.enable forces dns = "systemd-resolved", which pushes DHCP
    # nameservers onto wifi as a second DefaultRoute next to Tailscale's
    # ~. catch-all. MagicDNS + Technitium should be the only recursive path.
    dns = lib.mkForce "none";
  };
  services.logind.settings.Login.HandlePowerKey = "suspend";

  i18n = {
    defaultLocale = "en_CA.UTF-8";
    extraLocaleSettings = {
      LC_COLLATE = "C.UTF-8";
    };
  };

  users.extraUsers.nico = {
    isNormalUser = true;
    # Leave the user manager up after graphical logout.
    linger = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "i2c" # for external monitor brightness control
    ];
  };

  environment.variables.EDITOR = "nvim";

  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    file
    psmisc
    usbutils
    sshfs
    smartmontools
  ];

  services = {
    # openssh + tailscale --ssh: see ./ssh.nix
    gvfs.enable = true;
    locate.enable = true;
    smartd.enable = true;
    journald.settings.Journal.SystemMaxUse = "500M";
    fstrim.enable = true;
    upower.enable = true;
    udisks2.enable = true;
    fwupd.enable = true;
    chrony.enable = true;
    tailscale.enable = true;
    # "client" keeps exit-node use available (e.g. Mullvad) when you opt in;
    # do not set a default --exit-node here — leave Mullvad off unless enabled by hand.
    tailscale.useRoutingFeatures = "client";
    # resolved + Tailscale: needed so MagicDNS survives resume. Do not cache
    # NXDOMAIN — a public resolver can answer first while the lab DNS is still
    # coming up after suspend, and that negative would otherwise stick.
    resolved = {
      enable = true;
      settings.Resolve.Cache = "no-negative";
    };
  };

  programs = {
    fish.enable = true;
    # /var/cache/ccache for nixbld; extra-sandbox-paths bind-mounts it.
    ccache.enable = true;
    # System PATH so sudo nh matches /run/current-system/sw/bin/nh.
    # NH_FLAKE is also in the daemon/agent environment (HM session vars
    # are not). clean.enable stays off; prune by hand.
    nh = {
      enable = true;
      flake = "/home/nico/src/nix-config";
    };

    appimage.enable = true;
    appimage.binfmt = true;

    partition-manager.enable = true;
    partition-manager.package = pkgs.kdePackages.partitionmanager;

    wireshark.enable = true;
    wireshark.package = pkgs.wireshark;
  };

  hardware.i2c.enable = true; # used for external monitor brightness control

  security.polkit.enable = true;

  # Allow kde connect via home-manager
  networking.firewall = rec {
    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
    allowedUDPPortRanges = allowedTCPPortRanges;
  };
}
