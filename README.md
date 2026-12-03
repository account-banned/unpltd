# unpltd-net

Home network and server setup for a family, built so that everything is simple to run and easy to follow.

## Start here

1. Read [network_current.md](network_current.md) to see how the network works today.
2. Read [network_proposed.md](network_proposed.md) to see where it's going.
3. Follow [setup_steps.md](setup_steps.md) one chunk at a time. Each step has a "done when" check.

## What's in this repo

| Path | What it is |
| --- | --- |
| `network_current.md` | Current network: devices, addresses, and diagram |
| `network_proposed.md` | Planned network: devices, addressing, port forwarding, and setup order |
| `setup_steps.md` | Step-by-step checklist, in small chunks |
| `docker/` | Docker Compose files, one folder per service |
| `diagrams/` | Mermaid diagram sources for the network |
| `scripts/` | Helper scripts for the server |

## Services

| Service | Folder | Address |
| --- | --- | --- |
| Dockhand (Docker management) | `docker/dockhand/` | http://192.168.1.50:3000 |
| Pi-hole (ad blocking and DNS) | `docker/pihole/` | 192.168.1.5 |
| Nginx Proxy Manager (routing for `*.unpltd.net`) | `docker/npm/` | http://192.168.1.50:81 |
| DuckDNS (keeps the public name up to date) | `docker/duckdns/` | No ports |
| Minecraft | Not written yet | 192.168.1.50:25565 |

## Before you deploy anything

- **Replace every `CHANGE_ME`** in the compose files with your own values. Passwords and tokens must not be left as placeholders.
- **Never commit secrets.** Passwords, DuckDNS tokens, and Dockhand logins should stay out of this repo. If one is committed by accident, change it right away.
- **Check the timezone** in each compose file.
- **Use Dockhand to deploy** the stacks after it's running. Only one tool should manage each container.

## Safety notes

- Dockhand has full control of Docker on the server. Keep it on the home network only and turn on its login.
- Only the Minecraft port (TCP 25565) is open to the internet. Everything else stays inside the home network.
- Keep the Minecraft whitelist on so only approved friends can join.
