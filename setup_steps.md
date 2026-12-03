# Setup Steps

Work through these in order. Each step has a "done when" check. Don't move on until it passes.

## Before you start

- Tell the family there will be a short internet outage during steps 1 and 2.
- Keep the old Pi-hole running, and keep the Deco's DNS pointed at it, until step 11. That way the house keeps working.

## Chunk 1: Router

1. **Put the Hitron in bridge mode.** Log in to the Hitron admin page, turn on bridge mode, and plug the Deco into the Hitron's Ethernet port.
   - Done when: the Deco app shows it has internet and a public IP.

## Chunk 2: Deco network

2. **Shrink the Deco's DHCP range** to `192.168.1.100-150`.
   - Done when: the range shows in the Deco app.
3. **Set a static IP for OMV** to `192.168.1.50` (as a reservation on the Deco, and on OMV itself).
   - Done when: OMV shows `192.168.1.50` after a reboot.

## Chunk 3: Dockhand

4. **Deploy Dockhand** on OMV using `docker/dockhand/docker-compose.yml`, through the OMV Compose plugin or `docker compose up -d`.
5. **Turn on Dockhand's login** (Settings > Authentication) and set a strong password.
   - Done when: `http://192.168.1.50:3000` asks for a login.

## Chunk 4: macvlan

6. **Create the `lan-macvlan` network in Dockhand.** Only Pi-hole uses it.
   - Driver: macvlan
   - Parent: OMV LAN interface (run `ip -br link` to find it)
   - Subnet: `192.168.1.0/24`
   - Gateway: `192.168.1.1`
   - Done when: the network appears in Dockhand's Networks list.

## Chunk 5: Clean up old containers

7. **Remove stray containers** left over from the OMV Compose plugin, so only Dockhand manages them. Leave the old Pi-hole running until step 11.
   - Done when: the only containers left are the ones Dockhand manages, plus the old Pi-hole.

## Chunk 6: Minecraft

8. **Find Minecraft in Dockhand.** If it isn't detected, deploy it as a new stack.
   - Done when: the server shows as running in Dockhand, and a local Minecraft client can join at `192.168.1.50:25565`.
9. **Set the port forward** on the Deco for TCP 25565 to `192.168.1.50:25565`.
   - Done when: a friend (or a phone on mobile data) can join at the DuckDNS name.

## Chunk 7: Pi-hole

10. **Deploy Pi-hole** from `docker/pihole/docker-compose.yml`. Change `CHANGE_ME` and the timezone first. Then add the `*.unpltd.net` wildcard pointing to `192.168.1.50`.
    - Done when: `http://192.168.1.5/admin` loads, and a DNS lookup pointed at `192.168.1.5` returns an answer.
11. **Point the Deco's DNS at `192.168.1.5`** and retire the old Pi-hole.
    - Done when: a family device shows Pi-hole queries, and the internet still works.

## Chunk 8: Nginx Proxy Manager

12. **Move the OMV web UI off ports 80 and 443.** Change them in OMV's general settings (look for the web administrator port).
    - Done when: OMV's web UI loads at `http://192.168.1.50:<new port>`, and ports 80 and 443 are free.
13. **Deploy NPM** from `docker/npm/docker-compose.yml`. It runs on OMV's address, not its own.
    - Done when: `http://192.168.1.50:81` loads.
14. **Add proxy hosts** for the `*.unpltd.net` names (for example, `dashboard.unpltd.net`), pointing to the app on `192.168.1.50` and its port.
    - Done when: a family device can open one of those names in a browser.
