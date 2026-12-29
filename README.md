# pi-os

A custom Raspberry Pi 5 OS image for a self-hosted home server, built on Raspberry Pi OS Lite (64-bit) with [pi-gen](https://github.com/RPi-Distro/pi-gen).

**Status: first draft. Nothing here has run on a real Pi yet. Do not use this for anything you care about.**

## Aims

- **Fast:** SSH ready within 15 seconds of power-on
- **Light:** under 300 MB of RAM in use at idle, before user services
- **Reliable:** automatic restarts, health checks, security updates, log limits
- **Resilient:** read-only system partition, separate data partition, hardware watchdog, off-device backups, and later A/B updates with rollback

These are draft targets and have not been measured yet.

## Planned contents

SSH, Tailscale and Docker always on. Dashboard and desktop start only on demand.

## Layout

- `config`, `scripts/build.sh`: pi-gen settings and a build script using a pinned pi-gen commit
- `stage-pios/`: packages, first-boot partitioning, firewall, watchdog and services
- `apps/`: Docker Compose files for the apps
- `docs/user-data.example`: first-boot user and SSH key settings

On first boot the image adds a data partition to the disk it started from. It needs a disk of at least 64 GB.

## Secrets

No passwords, keys or tokens belong in this repository or in the image.
