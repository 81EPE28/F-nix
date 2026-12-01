final: prev: {
  dbus = prev.dbus.override { enableSystemd = false; };

  libinput = prev.libinput.override {
    udev = final.libudev-zero;
    wacomSupport = false;
  };

  lvm2 = prev.lvm2.override { udevSupport = false; };

  procps = prev.procps.override { withSystemd = false; };
}
