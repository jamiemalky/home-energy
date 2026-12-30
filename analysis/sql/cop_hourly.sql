-- Heat pump COP, hour by hour over the last 24 hours, with a 24-hour total.
--
-- Heat delivered = flow (l/h) / 3600 * 4.18 kJ/(kg K) * (flow temp - return temp), in kW.
-- Electricity    = the outdoor unit's own power reading (hmux0), in kW.
-- Energy         = each 30-second sample * 30 s, summed and converted to kWh.
-- COP            = total heat / total electricity for each hour (not an average of ratios).
--
-- Assumptions and limits:
--   * Samples are every 30 seconds; gaps in logging make the kWh figures low but leave COP fair.
--   * Electricity excludes the indoor circulation pump, so whole-system COP is slightly lower.
--   * Standby draw while the compressor is off is included.
--   * Hot water is included: an hour with a high flow temperature is a cylinder charge.
--   * Flow and return temperatures resolve to about 0.1 C, so single hours with a small
--     temperature difference are noisy; the daily total is the figure to trust.
--   * The last row (blank hour) is the 24-hour total.
--
-- Run on the data container:
--   sudo -u postgres psql energy -P pager=off -f cop_hourly.sql

WITH s AS (
  SELECT ts,
    max(value) FILTER (WHERE metric = 'hmux0_BuildingCircuitFlow') / 3600 * 4.18
      * (max(value) FILTER (WHERE metric = 'hmux0_RunDataFlowTemp')
       - max(value) FILTER (WHERE metric = 'hmux0_RunDataReturnTemp')) AS heat_kw,
    max(value) FILTER (WHERE metric = 'hmux0_RunDataElectricPowerConsumption') / 1000 AS elec_kw,
    max(value) FILTER (WHERE metric = 'hmux0_RunDataFlowTemp') AS ft,
    max(value) FILTER (WHERE metric = 'hmux0_RunDataAirInletTemp') AS air
  FROM readings
  WHERE source = 'ebusd' AND ts > now() - interval '24 hours'
  GROUP BY ts
)
SELECT date_trunc('hour', ts) AS hour,
  round(avg(air)::numeric, 1) AS air_c,
  round(avg(ft) FILTER (WHERE elec_kw > 0.1)::numeric, 1) AS flow_c,
  round((sum(heat_kw) * 30 / 3600)::numeric, 2) AS heat_kwh,
  round((sum(elec_kw) * 30 / 3600)::numeric, 2) AS elec_kwh,
  round((sum(heat_kw) / nullif(sum(elec_kw), 0))::numeric, 2) AS cop
FROM s
GROUP BY ROLLUP (date_trunc('hour', ts))
ORDER BY 1 NULLS LAST;
