# Home server (infrastructure)

The home server runs the data stack: MQTT broker, Node-RED, PostgreSQL,
Grafana and the analysis code. See stage 3 in
[the project proposal](../docs/project_proposal.md).

## Hardware

| Item | Detail |
| --- | --- |
| Machine | HP EliteDesk 800 G3 Mini, bought used |
| CPU | Intel Core i5-6500T (4 cores, 35 W) |
| RAM | 8 GB DDR4 (two slots, up to 32 GB) |
| Storage | 256 GB NVMe SSD (system and data) |
| Network | Wired ethernet to the router |
| Power | Mains only; no battery backup |

## Operating system

| Item | Detail |
| --- | --- |
| Hypervisor | Proxmox VE `<version from the top of the web interface>` |
| Installed | 2026-11-21 |
| Filesystem | ext4 (installer default) |
| Update source | No-subscription repository (enterprise repositories disabled) |

## Network

Devices that other systems connect to (the server, the data container, the eBUS adapter, the grid meter bridge and the GX) have fixed addresses set on the devices themselves, outside the router's DHCP range, so a router reset doesn't move them. The addresses are kept in a private note, not in this repository.

A replacement router must keep the same LAN range, DHCP range and Wi-Fi name and password. If a device's address changes, update: `/etc/default/ebusd` (eBUS adapter), `/data/em112/socat/run` on the GX (grid meter bridge), and the Victron GX broker in the server's Node-RED (GX).

## BIOS settings

Changed from the defaults (press F10 at power-on to reach the BIOS):

| Setting | Value | Why |
| --- | --- | --- |
| Virtualization Technology (VT-x) | Enabled | Needed to run virtual machines |
| VT-d | Enabled | Lets virtual machines use hardware directly if needed later |
| After Power Loss | Power On | Server restarts by itself after a power cut |
| Secure Boot | Disabled | Simplest route for the Proxmox installer |

## Data container

| Item | Detail |
| --- | --- |
| Container | 101 (`data`), Debian, unprivileged, start at boot |
| IP address | `servers fixed address` |
| Resources | 2 cores, 4 GB RAM, 64 GB disk |
| Services | Mosquitto (MQTT broker), PostgreSQL (database `energy`, user `energy`), Node-RED (`http://192.168.8.21:1880`) |
| Victron link | Node-RED connects to the GX MQTT broker on port 8883 with TLS (GX security profile: Secured) |
| Database link | Node-RED connects to PostgreSQL on 127.0.0.1:5432 without SSL (same container) |

## ebusd (heat pump data)
 
| Item | Detail |
| --- | --- |
| Adapter | eBUS Adapter Stick C6 at `eBUS fixed address`, Wi-Fi, wired in parallel at the sensoCOMFORT backplate |
| Software | ebusd 26.1, installed in the data container from the GitHub release `.deb` (does not update automatically) |
| Definitions | Local copy of the ebusd configuration in `/opt/ebusd-config` (cloned from github.com/eBUS/ebus.github.io) |
| Outdoor unit | Reports as `HMUX0`, which has no official definition file. `08.hmu.csv` was copied to `08.hmux0.csv`; most values decode, but `CurrentYieldPower`, `RunDataStatuscode`, `ConsumptionTotal` and `YieldTotal` do not |
| Devices found | `hmux0` (outdoor unit, address 08), `ctlv3` (sensoCOMFORT, 15), `vwzio` (VWZ AI control box, 76) |
| VWZ AI | Only offers service-level test readings (three-way valve, cylinder and outdoor temperature) that return nothing unless test mode is on. Not used; ebusd stays at its default access level so the test-mode writes can't be reached |
| Use | Read-only. No settings are written to the heat pump |
 
Settings in `/etc/default/ebusd`:
 
```
EBUSD_OPTS="--scanconfig --configpath=/opt/ebusd-config/en -d ens:<adapter-ip>:9999 --latency=50 --mqtthost=localhost --mqttport=1883 --mqttjson"
```
 

## Checks

| Date | Test | Result |
| --- | --- | --- |
| 2026-11-21 | Pulled the power plug, restored it, no other action | Booted unaided; web interface back within a few minutes |

## Rebuild from scratch

1. Download the Proxmox VE ISO from proxmox.com/downloads and write it to a
   USB stick with Rufus (DD mode).
2. Apply the BIOS settings above.
3. Boot from USB (F9 at power-on) and install with the network settings above.
4. In the web interface: Updates → Repositories, disable the enterprise
   repositories, add No-Subscription, then Refresh and Upgrade.
5. Restore the containers and data from backup (backup setup to follow).

Passwords are kept in a password manager, never in this repository.

## Maintenance

- Enter the data container from the Proxmox host shell with `pct enter 100` (no container password needed).
- Update monthly: `apt update && apt upgrade -y` in the container, and Updates → Refresh → Upgrade for the Proxmox host. Stale package lists cause 404 errors on install.
- `export LC_ALL=C.UTF-8` is set in the container's `/root/.bashrc` to stop locale warnings.
