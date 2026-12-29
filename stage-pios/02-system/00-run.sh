#!/bin/bash -e
rsync -a --chown=root:root files/ "${ROOTFS_DIR}/"
install -d "${ROOTFS_DIR}/data" "${ROOTFS_DIR}/mnt/media"

# pios-firstboot sizes the partitions, so stop the stock step that gives root the whole disk.
sed -i -E 's/ resize( |$)/\1/; s/[[:space:]]*$//' "${ROOTFS_DIR}/boot/firmware/cmdline.txt"
if ! grep -q cgroup_enable=memory "${ROOTFS_DIR}/boot/firmware/cmdline.txt"; then
    sed -i '1s/$/ cgroup_enable=memory cgroup_memory=1/' "${ROOTFS_DIR}/boot/firmware/cmdline.txt"
fi

cat >> "${ROOTFS_DIR}/etc/fstab" <<'EOF'
LABEL=pios-data  /data       ext4  defaults,noatime,nofail,x-systemd.device-timeout=60s  0  2
LABEL=media      /mnt/media  auto  noatime,nofail,x-systemd.device-timeout=5s  0  0
EOF

sed -i '1s/$/ quiet loglevel=3 panic=10/' "${ROOTFS_DIR}/boot/firmware/cmdline.txt"
# No camera or DSI screen to look for, and no rainbow splash.
sed -i -E 's/^(camera_auto_detect|display_auto_detect)=1/\1=0/' "${ROOTFS_DIR}/boot/firmware/config.txt"
printf '\n[all]\ndisable_splash=1\nboot_delay=0\n' >> "${ROOTFS_DIR}/boot/firmware/config.txt"

on_chroot <<'EOF'
# Apps are started by pios.target, after remote access is up.
systemctl disable docker.service docker.socket containerd.service
systemctl enable ssh.service tailscaled.service pios-firstboot.service pios-health.timer pios-backup.timer nftables.service
systemctl set-default multi-user.target
systemctl enable pios.target pios-media-drive.service
systemctl --global enable ytplayer.service
# Not needed on every boot of a server.
systemctl disable e2scrub_reap.service udisks2.service
systemctl mask NetworkManager-wait-online.service
EOF
