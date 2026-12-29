# pi-os

A custom Raspberry Pi 5 OS image for a self-hosted home server, built on Raspberry Pi OS Lite (64-bit) with [pi-gen](https://github.com/RPi-Distro/pi-gen).

**Status: early planning. There is no image to flash yet.**

## Aims

- **Fast:** SSH ready within 15 seconds of power-on
- **Light:** under 300 MB of RAM in use at idle, before user services
- **Reliable:** automatic restarts, health checks, security updates, log limits
- **Resilient:** read-only system partition, separate data partition, hardware watchdog, off-device backups, and later A/B updates with rollback

These are draft targets and have not been measured yet.

## Planned contents

SSH, Tailscale and Docker always on. Dashboard and desktop start only on demand.

## Secrets

No passwords, keys or tokens belong in this repository or in the image.
