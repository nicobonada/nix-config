{ inputs, config, ... }:
{
  imports = [ inputs.pollen.homeModules.pollen ];

  # Settings-only: NixOS installs pollen-desktop system-wide
  # (nixos/common/pollen.nix). Fastmail CalDAV lives here because
  # pollen.toml is generated from these settings on every switch.
  programs.pollen = {
    enable = true;
    package = null;
    settings = {
      calendar = {
        enabled = true;
        refresh_minutes = 15;
        account.fastmail = {
          type = "caldav";
          provider = "custom";
          name = "Fastmail";
          server_url = "https://caldav.fastmail.com/dav/";
          username = "nico@bonada.ca";
          credential_source = "file";
          password_file = config.sops.secrets."noctalia/caldav_password".path;
          calendars = [ ];
        };
      };
    };
  };

  # Fastmail CalDAV secret (Noctalia-era key name kept). The age key is
  # set in nico.nix so this decrypts even without other sops wiring.
  sops.secrets."noctalia/caldav_password" = {
    sopsFile = ../../../secrets/noctalia.yaml;
  };
}
