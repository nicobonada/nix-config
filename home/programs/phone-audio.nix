{ pkgs, ... }:
let
  # Env knobs: PHONE_SERIAL, PHONE_AUDIO_BUFFER (ms, default 50),
  # PHONE_AUDIO_SOURCE (scrcpy --audio-source, default playback),
  # PHONE_AUDIO_DUP (1 = keep the phone audible, playback source only).
  #
  # Phones drop off the USB bus (cable nudge, charger swap, screen lock).
  # Re-arm instead of exiting so audio resumes when the device returns.
  phoneAudio = pkgs.writeShellApplication {
    name = "phone-audio";
    runtimeInputs = with pkgs; [
      android-tools
      scrcpy
    ];
    text = ''
      serial="''${PHONE_SERIAL:-}"
      buffer="''${PHONE_AUDIO_BUFFER:-50}"
      source="''${PHONE_AUDIO_SOURCE:-playback}"
      dup="''${PHONE_AUDIO_DUP:-0}"

      # Optional -s, so a second attached device cannot steal the stream.
      adb_args=()
      if [ -n "$serial" ]; then
        adb_args+=(-s "$serial")
      fi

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

      while :; do
        if ! adb "''${adb_args[@]}" wait-for-device; then
          sleep 2
          continue
        fi

        echo "phone-audio: streaming $source to the default sink" >&2
        scrcpy "''${adb_args[@]}" \
          --no-video \
          "''${audio_args[@]}" \
          --audio-buffer="$buffer" || true
        sleep 1
      done
    '';
  };
in
{
  home.packages = [ phoneAudio ];
}
