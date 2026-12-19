{ pkgs, ... }:
let
  # Env knobs: PHONE_SERIAL, PHONE_AUDIO_ADDR (ip[:port] for classic
  # "adb tcpip 5555"), PHONE_AUDIO_BUFFER (ms, default 50),
  # PHONE_AUDIO_SOURCE (scrcpy --audio-source, default playback),
  # PHONE_AUDIO_DUP (1 = keep the phone audible, playback source only).
  #
  # Phones drop off the USB bus (cable nudge, charger swap, screen lock).
  # Re-arm instead of exiting so audio resumes when the device returns.
  phoneAudio = pkgs.writeShellApplication {
    name = "phone-audio";
    runtimeInputs = with pkgs; [
      android-tools
      avahi
      coreutils
      gawk
      scrcpy
    ];
    text = ''
      buffer="''${PHONE_AUDIO_BUFFER:-}"
      source="''${PHONE_AUDIO_SOURCE:-playback}"
      dup="''${PHONE_AUDIO_DUP:-0}"

      # Bare address means the classic "adb tcpip 5555" port.
      addr="''${PHONE_AUDIO_ADDR:-}"
      case "$addr" in
        "" | *:*) ;;
        *) addr="$addr:5555" ;;
      esac

      # A pinned target (serial or address) is never replaced by discovery.
      pinned="''${PHONE_SERIAL:-$addr}"
      serial="$pinned"
      announced=0

      # Mirrors scrcpy's own list. Checked up front because a bad value
      # would otherwise spin the retry loop forever.
      case "$source" in
        output | playback | mic | mic-unprocessed | mic-camcorder | \
          mic-voice-recognition | mic-voice-communication | voice-call | \
          voice-call-uplink | voice-call-downlink | voice-performance)
          ;;
        *)
          echo "phone-audio: unknown PHONE_AUDIO_SOURCE=$source" >&2
          exit 2
          ;;
      esac

      audio_args=(--audio-source="$source")

      # --audio-dup keeps device playback alive while it streams; it implies
      # the playback source (Android 13+) and is meaningless elsewhere.
      if [ "$dup" != 0 ]; then
        if [ "$source" = playback ]; then
          audio_args+=(--audio-dup)
        else
          echo "phone-audio: skipping PHONE_AUDIO_DUP ($source is not playback)" >&2
        fi
      fi

      # Bound every adb call: a stale mDNS advert or dead Wi-Fi target can
      # block `adb connect` until the kernel TCP timeout, wedging the loop.
      reachable() {
        if [ -n "$serial" ]; then
          timeout 3 adb -s "$serial" get-state >/dev/null 2>&1
        else
          timeout 3 adb get-state >/dev/null 2>&1
        fi
      }

      tcp_reachable() {
        local host="''${1%:*}" port="''${1##*:}"
        timeout 2 "$BASH" -c "exec 3<>/dev/tcp/\"\$1\"/\"\$2\"" _ \
          "$host" "$port" >/dev/null 2>&1
      }

      connect_target() {
        local target="$1"
        if ! tcp_reachable "$target"; then
          return 1
        fi
        timeout 3 adb disconnect "$target" >/dev/null 2>&1 || true
        timeout 5 adb connect "$target" >/dev/null 2>&1 || true
        serial="$target"
        reachable
      }

      # Wireless debugging advertises _adb-tls-connect._tcp, and its port
      # changes on every reboot. adb's own mdns backend is not in this
      # build ("mdns is not supported"), so ask avahi instead. Returns 1
      # when nothing is pairing-enabled on the network.
      connect_discovered() {
        local target
        target=$(timeout 5 avahi-browse -prct _adb-tls-connect._tcp 2>/dev/null |
          awk -F';' '$1 == "=" && $3 == "IPv4" { print $8 ":" $9; exit }')
        if [ -z "$target" ]; then
          return 1
        fi
        connect_target "$target"
      }

      ensure_device() {
        reachable && return 0

        # TCP transports die on reboot or Wi-Fi change: re-open them.
        case "$serial" in
          *:*)
            connect_target "$serial" && return 0
            ;;
        esac

        if [ -n "$pinned" ]; then
          return 1
        fi

        # Forget the stale discovered port so discovery can find the new one.
        serial=""
        connect_discovered
      }

      while :; do
        if ! ensure_device; then
          if [ "$announced" != 1 ]; then
            echo "phone-audio: no device yet - waiting for USB or wireless" \
              "debugging" >&2
            announced=1
          fi
          sleep 2
          continue
        fi
        announced=0

        # Optional -s, so a second attached device cannot steal the stream.
        adb_args=()
        if [ -n "$serial" ]; then
          adb_args=(-s "$serial")
        fi

        # Wi-Fi jitter needs a deeper buffer than the USB default of 50 ms.
        effective_buffer="$buffer"
        if [ -z "$effective_buffer" ]; then
          case "$(adb "''${adb_args[@]}" get-serialno 2>/dev/null || :)" in
            *:*) effective_buffer=150 ;;
            *) effective_buffer=50 ;;
          esac
        fi

        echo "phone-audio: streaming $source from ''${serial:-default device}" \
          "(buffer ''${effective_buffer}ms)" >&2
        scrcpy "''${adb_args[@]}" \
          --no-video \
          "''${audio_args[@]}" \
          --audio-buffer="$effective_buffer" || true
        sleep 1
      done
    '';
  };
in
{
  home.packages = [ phoneAudio ];
}
