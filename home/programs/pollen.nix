{ config, ... }:
{
  # Fastmail CalDAV for Pollen's calendar. Secret name keeps its Noctalia-era
  # key in secrets/noctalia.yaml; the age key is set in nico.nix.
  sops.secrets."noctalia/caldav_password" = {
    sopsFile = ../../secrets/noctalia.yaml;
  };

  # Pollen reads ~/.config/pollen/*.toml in alphabetical order; Settings
  # writes its own changes to ~/.local/state/pollen/pollen.toml on top.
  xdg.configFile."pollen/fastmail-caldav.toml".text = ''
    [calendar]
    enabled = true
    refresh_minutes = 15

    [calendar.account.fastmail]
    type = "caldav"
    provider = "custom"
    name = "Fastmail"
    server_url = "https://caldav.fastmail.com/dav/"
    username = "nico@bonada.ca"
    credential_source = "file"
    password_file = "${config.sops.secrets."noctalia/caldav_password".path}"
    calendars = []
  '';
}
