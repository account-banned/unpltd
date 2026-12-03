# Proposed Home Network

## Diagram

See [diagrams/network_proposed.mmd](diagrams/network_proposed.mmd) (Mermaid source).

## Devices

| Device | Address | Role |
| --- | --- | --- |
| Rogers Hitron | 192.168.100.1 (admin only) | Modem in bridge mode |
| TP-Link Deco M5 (unconfirmed) | 192.168.1.1 | Router, Wi-Fi, DHCP |
| OpenMediaVault | 192.168.1.50 | Storage and Docker host |
| Pi-hole | 192.168.1.5 (macvlan) | DNS and ad blocking |
| Nginx Proxy Manager | 192.168.1.50 (ports 80, 443, 81) | Routes *.unpltd.net to apps |
| Dockhand | 192.168.1.50:3000 | Docker management UI |
| Minecraft | 192.168.1.50:25565 | Game server |
| DuckDNS | 192.168.1.50 | Keeps yourname.duckdns.org pointed at home |
| Vaultwarden, Jellyfin, Immich, and others | 192.168.1.50:<port> | Family apps, reached through NPM |

## Addressing

| Range | Use |
| --- | --- |
| 192.168.1.1 | Deco (gateway) |
| 192.168.1.2-31 | Docker macvlan auto-assignment (only Pi-hole uses a fixed IP) |
| 192.168.1.5 | Pi-hole (macvlan) |
| 192.168.1.32-99 | Other static addresses (OMV is .50) |
| 192.168.1.50 | OMV (NPM, Dockhand, Minecraft, DuckDNS, family apps) |
| 192.168.1.100-150 | DHCP for family devices |

## Port forwarding

| Port | Protocol | Goes to | Purpose |
| --- | --- | --- | --- |
| 25565 | TCP | 192.168.1.50:25565 | Minecraft (set on the Deco) |

## Setup order

The full, step-by-step version is in [setup_steps.md](setup_steps.md). In short:

1. Bridge the Hitron and shrink the Deco's DHCP range.
2. Set OMV to a static `192.168.1.50`.
3. Deploy Dockhand, then turn on its login.
4. Create the `lan-macvlan` network in Dockhand (only Pi-hole uses it).
5. Clean up old containers from the OMV Compose plugin.
6. Deploy Minecraft and set the Deco port forward.
7. Deploy Pi-hole, add the wildcard, then point the Deco's DNS at `192.168.1.5`.
8. Move the OMV web UI off ports 80 and 443, then deploy Nginx Proxy Manager last.

## Pi-hole wildcard (*.unpltd.net)

Pi-hole's web UI only adds exact names, so the wildcard goes in a dnsmasq file inside the Pi-hole container:

```
address=/unpltd.net/192.168.1.50
```

Verify the `FTLCONF_misc_etc_dnsmasq_d` setting after the first start.

## Nginx Proxy Manager

- **Compose file:** `docker/npm/docker-compose.yml` (host network mode)
- **Ports:** 80 (HTTP), 443 (HTTPS), 81 (admin page at http://192.168.1.50:81)
- **Why host mode:** NPM can reach the family apps on OMV directly. A macvlan container can't reach the host's own IP, so NPM on its own address would fail to proxy them.
- **Prerequisite:** move the OMV web UI off ports 80 and 443 first.

## Minecraft and DuckDNS (not yet written)

- **Minecraft:** `itzg/minecraft-server` on 192.168.1.50:25565. Keep the whitelist on and accept the EULA with him.
- **DuckDNS:** keeps `yourname.duckdns.org` pointed at the public IP. Friends connect to `yourname.duckdns.org:25565`.
- **Requirements:** the Hitron in bridge mode, and a public IP from Rogers (not carrier-grade NAT). Check the Hitron's WAN address against whatismyip.com.

## Dockhand

- **Compose file:** `docker/dockhand/docker-compose.yml`
- **Web UI:** http://192.168.1.50:3000
- **Security:** Dockhand has the Docker socket, so it's a full admin tool. Keep it on the LAN only and enable login (Settings > Authentication).
- **Bootstrap:** Dockhand can't deploy itself. Start it with the OMV Compose plugin or `docker compose up -d` first. After that, use Dockhand to deploy the other stacks.

## Open items

- Confirm the Deco model (M5?).
- Decide whether Pi-hole or the Deco handles DHCP.
- Choose an SSL approach for `*.unpltd.net` (plain HTTP or a local CA).
- Confirm the OMV LAN interface name for the macvlan parent.
- Confirm the Rogers public IP is not CGNAT.
- Confirm where OMV's web UI port can be changed.
