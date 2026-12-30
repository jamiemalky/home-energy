-- Night-time (00:00-04:00) load per night: house total against the heat pump's share.
--
-- Used to find the cause of the 3-5 kW overnight peaks (late Nov 2026): the gap between
-- avg_house_w and avg_hp_w is the base load (about 0.4-0.5 kW), so the peaks were the
-- heat pump itself on cold nights.
--
-- samples_over_3kw counts 30-second readings, so 120 = one full hour above 3 kW.
-- Hours are UTC (the same as UK time in winter).
--
-- Run on the data container:
--   sudo -u postgres psql energy -P pager=off -f night_load.sql

SELECT date_trunc('day', ts)::date AS night,
  round(avg(value) FILTER (WHERE metric = 'ctlv3_OutsideTempAvg')::numeric, 1) AS outside_c,
  round(avg(value) FILTER (WHERE metric = 'consumption_power_w')) AS avg_house_w,
  round(max(value) FILTER (WHERE metric = 'consumption_power_w')) AS peak_house_w,
  count(*) FILTER (WHERE metric = 'consumption_power_w' AND value > 3000) AS samples_over_3kw,
  round(avg(value) FILTER (WHERE metric = 'hmux0_RunDataElectricPowerConsumption')) AS avg_hp_w
FROM readings
WHERE metric IN ('consumption_power_w', 'ctlv3_OutsideTempAvg', 'hmux0_RunDataElectricPowerConsumption')
  AND extract(hour FROM ts) < 4
  AND ts >= '2026-11-23'
GROUP BY 1 ORDER BY 1;
