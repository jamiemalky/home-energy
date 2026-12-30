# Victron GX (Venus OS)

Scripts that run on the Victron GX device. See the appendix in
[the project proposal](../docs/project_proposal.md) for how the
grid meter setup works.

## Firmware record

| Date | Firmware | Notes |
| --- | --- | --- |
| 2026-11-15 | v3.75 (standard), build 20260624163305 | Before upgrade. Grid meter services working. |
| 2026-11-15 | v3.85 (Large), build 20261022164917 | Upgraded to Large. Grid meter services came back up unaided using /data/bin/socat. Root password had to be set again after switching image type. |

**Rollback:** Remote Console → Settings → Firmware → Online updates →
Image type: Normal, then reinstall v3.75. Or use Settings → Firmware →
Stored backup firmware to boot the previous version.

## Files

| Repo path | Location on GX | Purpose |
| --- | --- | --- |
| `em112/socat/run` | `/data/em112/socat/run` | Virtual serial port linked to the Wi-Fi bridge |
| `em112/cgwacs/run` | `/data/em112/cgwacs/run` | Victron meter driver reading the EM112 |
| `rc.local` | `/data/rc.local` | Starts both services at boot |

Also required on the GX: a copy of socat at `/data/bin/socat`, so it
survives firmware updates.

## Restore after a firmware reset

Copy the files above back to their locations on the GX, make them
executable with `chmod +x`, copy socat to `/data/bin/`, then run
`/data/rc.local`.


## Agile export flow

`flows/agile_export.json` runs in Node-RED on the GX (since 10 Dec 2026). Every minute it sets the ESS grid setpoint to −3,600 W (export) when the Agile Outgoing price for the current half-hour is at or above 30p, it is outside the Cosy cheap windows (04:00–07:00, 13:00–16:00, 22:00–00:00), and the battery is above its reserve; otherwise 50 W. The reserve is 5% above the 20% minimum, plus enough during 16:00–19:00 to carry the house to the end of the peak.

- The export tariff code is read from the Octopus account API daily (and at start-up); prices are fetched hourly from the public products API.
- The API key is held in the http request node's credentials, so it isn't in the export. Replace the account number in the node's URL after importing.
- ESS scheduled charging still does the charging; this flow only adds exports.
- Enable and Disable buttons pause it without redeploying; it starts enabled after a restart.