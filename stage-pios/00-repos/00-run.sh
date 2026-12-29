#!/bin/bash -e
# Official Docker and Tailscale package sources.
install -d -m 0755 "${ROOTFS_DIR}/etc/apt/keyrings"
curl -fsSL https://download.docker.com/linux/debian/gpg -o "${ROOTFS_DIR}/etc/apt/keyrings/docker.asc"
curl -fsSL "https://pkgs.tailscale.com/stable/debian/${RELEASE}.noarmor.gpg" -o "${ROOTFS_DIR}/etc/apt/keyrings/tailscale.gpg"
chmod 0644 "${ROOTFS_DIR}"/etc/apt/keyrings/{docker.asc,tailscale.gpg}
cat > "${ROOTFS_DIR}/etc/apt/sources.list.d/docker.sources" <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: ${RELEASE}
Components: stable
Architectures: arm64
Signed-By: /etc/apt/keyrings/docker.asc
EOF
cat > "${ROOTFS_DIR}/etc/apt/sources.list.d/tailscale.sources" <<EOF
Types: deb
URIs: https://pkgs.tailscale.com/stable/debian
Suites: ${RELEASE}
Components: main
Signed-By: /etc/apt/keyrings/tailscale.gpg
EOF
on_chroot <<EOF
apt-get update
EOF
