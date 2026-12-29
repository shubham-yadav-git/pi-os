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
LABEL=media      /mnt/media  auto  noatime,nofail,x-systemd.device-timeout=15s  0  0
EOF

on_chroot <<'EOF'
systemctl enable pios-firstboot.service pios-app@media.service pios-app@home.service pios-health.timer pios-backup.timer \
    pios-forwarder.service pios-onedrive.service nftables.service
systemctl --global enable ytplayer.service
EOF
