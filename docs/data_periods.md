# Data periods

A record of events that change how the house's energy data should be read.
Analyses use this log to decide which days to include, exclude or flag.
Newest first. Dates marked *to confirm* need checking against the source.

| Date | Event | Effect on analysis |
| --- | --- | --- |
| 2026-12-28 | Hot water temperature raised to 55°C as not enough hot water for bath | Just a note |
| 2026-12-22 | Heating curve raised from 0.5 to 0.55: at 0.5 the house settled at about 17.5 °C against an 18.5 °C setpoint | Flow temperature and COP change from here; 19–22 Dec at 0.5 shows the curve's lower limit |
| 2026-12-19 | Heating curve lowered from 0.6 to 0.5 *(confirm date)* | Flow temperature and COP change from here; compare COP only within one curve setting |
| 2026-12-17 | Heating curve lowered from 0.7 to 0.6 *(confirm date)* | Flow temperature and COP change from here; compare COP only within one curve setting |
| 2026-12-14 | Hot water switched back from time-controlled to manual (reheats whenever the cylinder drops below target); time windows ran short for the household | Hot water cycles can fall in any price period again; compare hot water cost and COP before and after |
| 2026-12-14 | Heating curve lowered from 0.75 to 0.7; room setpoint raised from 18 °C to 18.5 °C *(confirm date)* | Flow temperature and COP change from here; compare COP only within one curve setting |
| <DATE> | Heatmiser room temperatures, targets and heating status logged every 60 s (from about <TIME>); hallway temperature added from the sensoCOMFORT | Start of room data: heat loss per room becomes possible |
| <DATE> | Import and export prices stored on the server in the `prices` table (backfilled two days) | Prices available for costs and the backtest from here |
| 2026-12-10 | Node-RED on the GX exports at −3.6 kW whenever Agile Outgoing is at or above 30p, outside the Cosy cheap windows, keeping a reserve during the 16:00–19:00 peak; scheduled charging unchanged | Battery behaviour changes from here: exports appear outside the scheduled charges |
| 2026-12-07 | Network moved to fixed addresses after the router reset; grid meter lost for a few minutes around 10:50 (inverter in passthrough) and Victron logging paused until Node-RED was updated | Short gaps in both sources this morning |
| 2026-12-07 | Weekly legionella cycle seen running 05:00–07:00 on Mondays: about 8.4 kWh of heat at COP about 1.4, cylinder to about 70 °C | Exclude Monday early mornings from normal hot water and COP analysis |
| 2026-12-06 | Heating curve changed to 0.75 (previous value to confirm); room setpoint 18 °C | Flow temperature and COP change from here; don't mix with earlier days when comparing COP |
| 2026-12-04 to 2026-12-06 | Router reset at 02:19 on 4 Dec moved the eBUS adapter's address; no heat pump data until 22:43 on 6 Dec | Heat pump data missing; Victron data unaffected |
| 2026-11-24 to 2026-12-07 | Night-time load investigated: the 3–5 kW overnight peaks were the heat pump's own draw on cold nights (old steeper curve, plus reheats); base load is a steady 0.4–0.5 kW | Explains the night spike; recheck on the first cold night at curve 0.75 |
| 2026-12-05 to 2026-12-06 | Heating off for pipework upgrade (5 Dec and morning of 6 Dec); flow with all circuits open rose from about 1,200 to 1,270 l/h | Exclude the outage and the reheat; heat pump flow and possibly COP change from here |
| 2026-12-03 | Manual battery export at a high Agile Outgoing price, 16:00–19:00, by setting the ESS grid setpoint negative *(confirm it ran)* | Not normal battery behaviour; exclude from strategy comparisons |
| 2026-12-02 | Victron Dynamic ESS switched off again (about 14:40); scheduled charging back on | Start of the second scheduled-charging period |
| 2026-12-01 | Victron Dynamic ESS on from about 12:35 (enabled in the VRM dashboard controls); scheduled charge levels disabled | One day of DESS data for comparison |
| 2026-11-30 | Heating system off about 13:00–17:00 for radiator drain-down | Exclude this window and the reheat afterwards from heat pump and night-load analysis |
| 2026-11-29 | eBUS adapter power interrupted (about 16:40); ebusd reconnected without data loss | None expected; check for a short gap in heat pump data |
| 2026-11-26 | sensoCOMFORT "Back-up boiler" set from DHW + heat to Off (no back-up heater fitted; probably switched on by mistake during the F.283 faults) | If night load changes from here, this setting was involved |
| 2026-11-25 to 2026-11-26 | Heat pump off for filter fitting and radiator work; house reheated overnight 25–26 Nov | Exclude both days from normal heat pump and night-load analysis |
| 2026-11-24 | Victron logging extended from 5 to about 55 readings (from about 10:45) | Grid meter counters, BMS and system state available from here |
| 2026-11-24 | Heat pump readings logged to PostgreSQL every 30 s (from about 10:16) | Start of high-resolution heat pump data |
| 2026-11-24 | System filter fitted on the heat pump primary circuit | Compare flow rate before and after |
| 2026-11-24 | Victron Dynamic ESS turned off; ESS scheduled charging to 100% in the Cosy cheap windows (04:00–07:00, 13:00–16:00, 22:00–00:00) | Start of the scheduled-charging period. DESS period ends |
| 2026-11-23 | Hot water target lowered from 50 °C to 45 °C | Hot water energy, cycle frequency and COP change from here |
| 2026-11-23 | DESS fortnightly battery balancing day (battery held high, grid used instead) | Exclude from analysis of DESS's everyday decisions |
| 2026-11-22 | Node-RED logging Victron readings to PostgreSQL every 30 s (from about 21:50) | Start of high-resolution database data |
| 2026-11-22 | Flow rate found to depend on open zones; one underfloor zone kept permanently open from this evening | Heat pump flow and possibly COP change from here |
| 2026-11-16 | Vaillant visit for repeated F.283 defrost faults *(date to confirm)* | Days with defrost faults (about 10–16 Nov) are not normal heat pump behaviour |
| 2026-11 (mid) | Import tariff switched to Octopus Cosy *(exact date to confirm from Octopus account)* | Tariff change: costs before and after are not directly comparable |
| 2026-11-12 | Heating changed from time-controlled with 15 °C night set-back to continuous | Night-time demand profile changes |
| 2026-11-03 | Hot water sensor moved to the cylinder outlet pipe; hot water no longer overheating | Hot water energy before this date is unrepresentative (about 10 kWh/day) |
| 2026-10-22 to 2026-11-07 | DESS working with Octopus prices; heat pump not yet operating normally | Development data window for stage 2 |
| Before 2026-10-22 | DESS not yet receiving Octopus prices | Exclude from any DESS comparison |
