#!/bin/bash
# Build the image with a pinned copy of the official pi-gen (arm64 branch).
set -euo pipefail
PI_GEN_COMMIT=ac7da68984dee90bee0e581a3dd2af067ec824bd   # 2026-11-30
repo=$(cd "$(dirname "$0")/.." && pwd)
work=${WORK:-$repo/work/pi-gen}
if [ ! -d "$work/.git" ]; then
    git init -q "$work"
    git -C "$work" remote add origin https://github.com/RPi-Distro/pi-gen.git
fi
git -C "$work" fetch -q --depth 1 origin "$PI_GEN_COMMIT"
git -C "$work" checkout -q "$PI_GEN_COMMIT"
cp "$repo/config" "$work/config"
rm -rf "${work:?}/stage-pios"
cp -a "$repo/stage-pios" "$work/stage-pios"
mkdir -p "$work/stage-pios/03-apps/files"
cp -a "$repo/apps" "$work/stage-pios/03-apps/files/"
cat > "$work/stage-pios/03-apps/00-run.sh" <<'EOF'
#!/bin/bash -e
install -d "${ROOTFS_DIR}/opt/pios"
rsync -a --chown=root:root --delete files/apps/ "${ROOTFS_DIR}/opt/pios/apps/"
EOF
chmod +x "$work/stage-pios/03-apps/00-run.sh"
touch "$work/stage2/SKIP_IMAGES"   # only export our own image
cd "$work"
./build-docker.sh
ls -lh "$work/deploy"
