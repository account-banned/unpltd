# Current Home Network

## Diagram

See [diagrams/network_current.mmd](diagrams/network_current.mmd) (Mermaid source).

## Devices

| Device | Address | Role |
| --- | --- | --- |
| Rogers Hitron | 192.168.0.1 | Modem and router (router mode) |
| TP-Link Deco M5 (unconfirmed) | 192.168.1.1 | Second router, Wi-Fi, DHCP |
| Pi-hole | 192.168.1.140 | DNS and ad blocking (host unknown) |
| OpenMediaVault | 192.168.1.133 | Storage and Docker |

## Notes

- The Hitron and the Deco are both routers, so the network is double NAT.
- DHCP uses the Deco's default range.
- Family devices use Pi-hole for DNS.
