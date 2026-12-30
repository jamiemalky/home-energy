-- Half-hourly electricity prices for the tariffs on the account (import and export).
-- Filled by the server's Node-RED "Prices" flow from the Octopus API.
CREATE TABLE prices (
  tariff_code text NOT NULL,              -- e.g. E-1R-AGILE-OUTGOING-19-05-13-M
  direction   text NOT NULL CHECK (direction IN ('import', 'export')),
  valid_from  timestamptz NOT NULL,
  valid_to    timestamptz,                -- null if open-ended
  p_per_kwh   double precision NOT NULL,  -- pence per kWh including VAT
  PRIMARY KEY (tariff_code, valid_from)
);
CREATE INDEX prices_direction_from ON prices (direction, valid_from);
GRANT SELECT, INSERT, UPDATE ON prices TO energy;
