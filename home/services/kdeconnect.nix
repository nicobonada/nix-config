{ pkgs, ... }:
let
  # KDE Connect mounts phone storage with sshfs at
  # $XDG_RUNTIME_DIR/<deviceId>. If kdeconnectd dies without unmounting
  # (crash, Wayland loss), the FUSE mount goes stale ("Transport endpoint
  # is not connected") and the next mountAndWait fails with sshfs exit 1
  # onto the occupied mountpoint. Around daemon start/stop, any
  # kdeconnect@ sshfs mount left is dead by definition: lazy-unmount it.
  # /run/wrappers/bin/fusermount3, not the store binary: unprivileged
  # FUSE mounts need the setuid wrapper.
  unmountStalePhoneMounts = pkgs.writeShellApplication {
    name = "kdeconnect-unmount-stale-phone-mounts";
    text = ''
      awk '$1 ~ /^kdeconnect@/ { print $2 }' /proc/mounts |
        while read -r mp; do
          /run/wrappers/bin/fusermount3 -uz "$mp" || true
        done
      true
    '';
  };
in
{
  services = {
    kdeconnect.enable = true;
  };

  # Phone Connect lists devices with `gdbus`. kdeconnect ships the daemon
  # and CLI only; without glib on PATH the widget stays on "No devices".
  home.packages = [ pkgs.glib ];

  systemd.user.services.kdeconnect.Service = {
    ExecStartPre = [ "${unmountStalePhoneMounts}/bin/kdeconnect-unmount-stale-phone-mounts" ];
    ExecStopPost = [ "${unmountStalePhoneMounts}/bin/kdeconnect-unmount-stale-phone-mounts" ];
  };
}
