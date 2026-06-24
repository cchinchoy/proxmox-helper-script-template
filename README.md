# Proxmox LXC Template Starter

Blank starter scripts for creating Proxmox LXC app installers.

## Files

- `community-script-blank.sh` - Community-Scripts style launcher based on the Zoraxy pattern.
- `blank-lxc-template.sh` - standalone Proxmox host-side LXC template.

## Intended Use

Use this as a separate GitHub repository for Proxmox/LXC installer work, separate from the application source repository.

For the YouTube downloader LXC, map the placeholders like this:

- `APP`: `YT Downloader`
- `var_tags`: `media`
- `var_cpu`: `2`
- `var_ram`: `2048`
- `var_disk`: at least `16`
- `var_os`: `debian`
- `var_version`: `13`
- install dir: `/opt/yt-downloader`
- service name: `yt-downloader`
- app port: `3000`
- downloads dir: `/srv/yt-downloads`

The LXC should install:

- `nodejs`
- `npm`
- `python3`
- `python3-venv`
- `ffmpeg`
- `openssh-server`
- `git`

Use uploaded `cookies.txt` files inside the app. Browser-profile cookie extraction from a Windows laptop will not work inside the LXC.
