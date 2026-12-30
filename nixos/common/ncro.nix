{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Mesh peer is the other seat, by bare MagicDNS hostname. No Tailscale
  # IPs or tailnet FQDNs in this (public) repo.
  peerHost = if config.networking.hostName == "seyruun" then "oakhill" else "seyruun";
  ncroPkg = config.services.ncro.package;

  # Tell the mesh peer this seat just built $OUT_PATHS, so it can drop any
  # cached negative narinfo for them. A failing hook must never stop builds.
  announceBuilt = pkgs.writeShellApplication {
    name = "ncro-announce-built";
    runtimeInputs = [ ncroPkg ];
    text = ''
      # Intentional splitting: $OUT_PATHS is a space-separated list.
      # shellcheck disable=SC2086
      ncro --config /etc/ncro/main.toml --announce-built $OUT_PATHS || true
    '';
  };
in
{
  # ncro fronts every substituter except FlakeHub (injected by the
  # Determinate daemon, with rotating keys — keep it direct, see the
  # substituters list below). Upstream public keys stay explicit in
  # default.nix, hence addUpstreamPublicKeys = false.
  services.ncro = {
    enable = true;
    addUpstreamPublicKeys = false;
    instances.main = {
      settings = {
        server = {
          listen = "127.0.0.1:8080";
          cache_priority = 30;
        };

        upstreams = [
          {
            url = "https://cache.lab.bonada.ca/lab";
            priority = 5;
            public_key = "lab:gmMRlAWDdgUZ0ksKcNpW6WfitoaEoXhYKUArA7Bg/Vc=";
          }
          {
            url = "https://cache.nixos.org";
            priority = 10;
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            url = "https://cache.numtide.com";
            priority = 20;
            public_key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
          }
          {
            url = "https://noctalia.cachix.org";
            priority = 20;
            public_key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
          }
          {
            url = "https://sonora.cachix.org";
            priority = 20;
            public_key = "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q=";
          }
          {
            url = "https://cache.lantian.pub/lantian";
            priority = 20;
            public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
          }
        ];

        fallback_cache = {
          enabled = true;
          url = "https://cache.nixos.org";
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        };

        logging.timestamps = false;

        # Gossip route decisions to the other seat over Tailscale.
        # ncro's parser requires every peer to carry a real public key
        # and mesh.enabled needs at least one peer — and oakhill's key
        # does not exist until oakhill has run ncro once. So v1 ships
        # mesh configured but disabled; preStart below still generates
        # each seat's identity (pubkey in the journal). Follow-up, once
        # both seats have logged their identity: set enabled = true and
        #   peers = [ { addr = "${peerHost}:7946"; public_key = "<other seat's hex key>"; } ];
        mesh = {
          enabled = false;
          bind_addr = "0.0.0.0:7946";
          private_key = "/var/lib/ncro-main/node.key";
          peers = [ ];
        };
      };
    };
  };

  # Generate the persistent mesh identity on first start. The public key
  # lands in the journal ("mesh node identity") for later pinning above.
  # The private key stays in the service state dir — never in git.
  # NOTE: attach to the template unit ("ncro@"), not "ncro@main" — a
  # standalone ncro@main.service definition would shadow the template
  # and lose its ExecStart.
  systemd.services."ncro@".serviceConfig.ExecStartPre = [
    "${lib.getExe ncroPkg} --generate-mesh-key /var/lib/ncro-main/node.key"
  ];

  # Mesh gossip only ever arrives over tailscale0 — the 0.0.0.0 bind above
  # is firewalled to that interface, never the LAN/WAN.
  networking.firewall.interfaces.tailscale0.allowedUDPPorts = [ 7946 ];

  nix.settings = {
    # ncro is the sole substituter for the caches it fronts; FlakeHub
    # stays direct (see above). Plain `substituters`, not extra-*, so
    # nothing else is probed first.
    substituters = lib.mkForce [
      "http://localhost:8080"
      "https://cache.flakehub.com"
      "https://edge.cache.flakehub.com"
    ];

    # Mixed .nar.xz/.nar.zst upstreams behind one URL: do not let Nix pin
    # a stale route/compression choice for its 30-day defaults.
    narinfo-cache-positive-ttl = 0;
    narinfo-cache-negative-ttl = 0;
    post-build-hook = lib.getExe announceBuilt;
  };
}
