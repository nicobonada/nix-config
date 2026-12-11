{ pkgs, ... }:
let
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

      # Optional -s, so a second attached device cannot steal the stream.
      adb_args=()
      if [ -n "$serial" ]; then
        adb_args+=(-s "$serial")
      fi

      while :; do
        if ! adb "''${adb_args[@]}" wait-for-device; then
          sleep 2
          continue
        fi

        echo "phone-audio: streaming to the default sink" >&2
        scrcpy "''${adb_args[@]}" \
          --no-video \
          --audio-source=playback \
          --audio-buffer="$buffer" || true
        sleep 1
      done
    '';
  };
in
{
  home.packages = [ phoneAudio ];
}
