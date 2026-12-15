#!/usr/bin/env bash
# Reload the Forge GNOME extension after resume from suspend.
# Forge's window tree ends up with null rects after a lid close/open, which makes
# it crash on new windows (incl. the wl-clipboard helper) -> slow paste + notification spam.
# See docs/troubleshooting/wl_clipboard_forge.md
set -u
EXT=forge@jmmaranan.com

dbus-monitor --system "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'" |
  while read -r line; do
    # PrepareForSleep(true) = going to sleep, (false) = just resumed
    if [[ $line == *"boolean false"* ]]; then
      sleep 3 # let monitors/outputs settle
      gnome-extensions disable "$EXT"
      sleep 1
      gnome-extensions enable "$EXT"
    fi
  done
