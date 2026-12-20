# padctl with the pieces its flake package omits: upstream ships only
# the binary (+ completions), while the daemon reads device TOMLs from
# a config dir (builtin fallback is hardcoded to /usr/share/padctl)
# and expects udev rules the installer would normally generate.
# Bundling them here lets consumers use one package: the home service
# passes --config-dir $out/share/padctl/devices, and NixOS picks up
# $out/etc/udev/rules.d/60-padctl.rules via services.udev.packages.
{
  padctlSrc,
  padctlUpstream,
  symlinkJoin,
}:
symlinkJoin {
  name = "padctl-${padctlUpstream.version or "upstream"}";
  paths = [ padctlUpstream ];
  postBuild = ''
    mkdir -p $out/share/padctl $out/etc/udev/rules.d
    cp -r ${padctlSrc}/devices $out/share/padctl/devices
    chmod -R u+w $out/share/padctl/devices
    rm -rf $out/share/padctl/devices/example

    # Y transforms stay upstream: the un-negate that fixed generic
    # uinput double-flips under the native encoder, whose encodeY
    # already inverts (capture-verified in both paths).

    # Turn the root output into the native UHID DualSense protocol
    # (upstream's dualsense-edge-native profile, applied directly: a
    # named profile selected via default_profile is a no-op in
    # selectOutputProfile). The generic uinput profile puts BTN_TOUCH
    # on the gamepad node, which udev classifies as a touchscreen (no
    # joystick tag, invisible to SDL evdev) and SDL exposes no
    # touchpad for it. UHID synthesizes real DualSense HID reports:
    # kernel hid-playstation creates a proper gamepad + multitouch
    # touchpad, and SDL/Steam HIDAPI sees touchpad packets. Sticks
    # become 8-bit in the native report (same as a wired DualSense).
    # TouchPad synthesizes a center touch+click; Mic the right contact.
    sed -i '/^\[output\]$/a backend = "uhid"\nprotocol = "dualsense-edge-usb"' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    sed -i 's/^pid = 0x0ce6/pid = 0x0df2/' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    sed -i 's/min = -32768, max = 32767/min = 0, max = 255/g' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    # Native validation requires logical M3/M4 (validator + encoder);
    # upstream names the same bits Paddle1/Paddle2 in both maps.
    sed -i 's/Paddle1/M3/g; s/Paddle2/M4/g' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    cat >> $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml <<'EOF'

    [output.touch_synthesis]
    left_button = "TouchPad"
    right_button = "Mic"
    left_x = 960
    right_x = 1440
    y = 540
    click = true

    [output.force_feedback]
    type = "rumble"
    EOF
    grep -q 'protocol = "dualsense-edge-usb"' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    grep -q 'pid = 0x0df2' $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml
    ${padctlUpstream}/bin/padctl --validate $out/share/padctl/devices/razer/raiju-v3-pro-ps5.toml

    install -Dm755 ${./padctl-reconnect} $out/bin/padctl-reconnect
    install -Dm755 ${./padctl-reconnect-launch} $out/bin/padctl-reconnect-launch

    # Mirrors upstream's generated 60-padctl.rules for the pads we own.
    # The usb_device rule matters: without it the daemon's startup scan
    # cannot open the dongle (0660 root:root) and misses pads that
    # enumerated before it started; the RUN+= line re-fires attach on
    # every hidraw add as a second safety net. Driver-block and
    # IMU-tagging rules are omitted: the Raiju config declares no
    # block_kernel_drivers and emits no IMU UHID companion.
    cat > $out/etc/udev/rules.d/60-padctl.rules <<'EOF'
    SUBSYSTEM=="misc", KERNEL=="uinput", TAG+="uaccess", GROUP="input", MODE="0660"
    SUBSYSTEM=="misc", KERNEL=="uhid", TAG+="uaccess", GROUP="input", MODE="0660"
    ACTION=="add", SUBSYSTEM=="input", KERNEL=="event*", ATTRS{idVendor}=="1532", ATTRS{idProduct}=="1024|1026|1027", GROUP="input", MODE="0660"
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1532", ATTR{idProduct}=="1024|1026|1027", TAG+="uaccess", GROUP="input", MODE="0660"
    EOF
    printf 'ACTION=="add", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1532", ATTRS{idProduct}=="1024|1026|1027", RUN+="%s/bin/padctl-reconnect-launch"\n' "$out" >> $out/etc/udev/rules.d/60-padctl.rules
  '';
  meta = {
    description = "padctl HID gamepad remapper with device configs and udev rules";
    mainProgram = "padctl";
  };
}
