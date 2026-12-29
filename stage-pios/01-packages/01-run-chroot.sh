#!/bin/bash -e
# Development and camera tools that Raspberry Pi OS Lite includes but a server does not need.
apt-get purge -y --autoremove gdb luajit lua5.1 manpages-dev mkvtoolnix rpicam-apps-lite v4l-utils p7zip-full
# Optional extras must not slow or hold up the boot.
for u in triggerhappy.service ModemManager.service nmbd.service samba-ad-dc.service; do
    systemctl disable "$u" 2>/dev/null || true
done
# These wait for private settings that are restored after flashing.
systemctl disable caddy.service smbd.service
