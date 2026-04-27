# Raspberry Pi Media Server Stack

This repository contains the configuration for my Raspberry Pi–based home media server.

It includes:

- Plex Media Server
- Sonarr
- Transmission
- Pi-hole
- Nginx (reverse proxy / dashboard)
- Tailscale (secure remote access)
- External HDD storage

The system is designed to run headless and be managed remotely using VS Code over SSH.

---

## Architecture Overview

The Raspberry Pi acts as:

- A Docker host
- A media server
- A DNS server (Pi-hole)
- A reverse proxy (nginx)
- A secure remote-access endpoint (Tailscale)

## Network Access

### Local Network

- `http://raspberrypi.local`
- `http://media.home`
- `http://192.168.x.x:32400`

### Remote Access (via Tailscale)

- `http://100.x.x.x:32400`
- `http://raspberrypi.tailnet-name.ts.net:32400`

No router port forwarding is required.

---

## Directory Structure

Example layout:

```txt
/mnt/media/
├── Torrents/
│ └── TV Shows/
├── Media/
│ ├── TV Shows/
│ └── Movies/
└── Docker/
```

Plex libraries point to:

/mnt/media/Media/TV Shows
/mnt/media/Media/Movies

Torrent downloads go to:

/mnt/media/Torrents

Sonarr imports, renames, and moves content into `/Media`.

---

## Mounting the External HDD

1. Identify the Drive

```bash
lsblk
```

Find your drive (e.g., /dev/sda1).

2. Create Mount Point

```bash
sudo mkdir -p /mnt/media
```

3. Get UUID

```bash
sudo blkid
```

Copy the UUID of your drive.

4. Add to fstab (Permanent Mount)
Edit:

sudo nano /etc/fstab
Add:

UUID=YOUR-UUID-HERE  /mnt/media  ext4  defaults,noatime  0  2
Replace:

YOUR-UUID-HERE

ext4 if using NTFS/exFAT

Save and exit.

5. Test Mount
sudo mount -a
If no errors, reboot:

sudo reboot
After reboot:

df -h
Confirm /mnt/media is mounted.

Docker Setup
Start services:

docker compose up -d
Stop services:

docker compose down
Restart Plex:

docker restart plex
Plex Configuration Notes
TV Show Naming Requirements
Correct format:

TV Shows/
└── Chernobyl (2019)/
    └── Season 01/
        ├── Chernobyl - S01E01.mkv
Important:

Use Season 01

Use S01E01 format

Avoid Show - Season 1 folder names

Tailscale Configuration for Full Quality Streaming
In Plex:

Settings → Network

LAN Networks:
100.64.0.0/10
Custom server access URLs:
http://TAILSCALE-IP:32400
Disable:

Plex Relay (optional but recommended)

This ensures remote Tailscale clients are treated as local.

Managing the Server
Recommended Workflow
Do NOT install VS Code on the Pi.

Instead:

Install VS Code on your computer

Use Remote SSH extension

Connect to:

ssh user@raspberrypi.local
Edit Docker, nginx, and config files remotely.

Troubleshooting
1. Plex Not Showing Shows
Check:

Folder structure

Season folder naming (Season 01)

Episode naming (S01E01)

Permissions

Force rescan:

Scan Library Files
2. HDD Not Mounting After Reboot
Check:

lsblk
cat /etc/fstab
sudo mount -a
Common causes:

Wrong UUID

Wrong filesystem type

Drive not getting enough power

3. USB Drive Randomly Disconnects
Possible causes:

Undervoltage

Weak power supply

Faulty USB cable

Check throttling:

vcgencmd get_throttled
If not 0x0, power supply is insufficient.

4. Plex Remote Streaming Low Quality
Check:

LAN Networks includes 100.64.0.0/10

Tailscale IP added as Custom Server URL

Plex Relay disabled

Client playback quality set to "Original"

5. Cannot Access via .local
.local depends on mDNS.

Windows may require:

Bonjour installed

Or use IP instead

Alternatively, use Tailscale MagicDNS.

Security Notes
No ports forwarded on router

Remote access via Tailscale only

Plex not exposed publicly

SSH secured with keys recommended

Future Improvements
Automated backups

SMART drive monitoring

Git-based config versioning

Automated media health checks
