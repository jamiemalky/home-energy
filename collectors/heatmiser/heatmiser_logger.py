#!/usr/bin/env python3
"""Poll the Heatmiser neoHub and write room temperatures to PostgreSQL.

Every POLL_SECONDS (default 60) it asks the hub for live data over its local
WebSocket API (wss://<hub>:4243, token from the Neo app) and inserts three
readings per thermostat into the `readings` table, with source 'heatmiser':

    room_temp_c:<zone>       measured room temperature (C)
    room_setpoint_c:<zone>   current target temperature (C)
    room_heat_on:<zone>      1 if the zone is calling for heat, else 0

Settings come from environment variables (see heatmiser.env.example):
    NEOHUB_HOST, NEOHUB_TOKEN, PGPASSWORD
    optional: PGHOST (127.0.0.1), PGDATABASE (energy), PGUSER (energy), POLL_SECONDS (60)

Test without touching the database:
    python3 heatmiser_logger.py --test
"""
import asyncio
import json
import logging
import os
import ssl
import sys
import time

import websockets

HOST = os.environ.get("NEOHUB_HOST", "")
TOKEN = os.environ.get("NEOHUB_TOKEN", "")
POLL_SECONDS = int(os.environ.get("POLL_SECONDS", "60"))

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("heatmiser")

INSERT = """
INSERT INTO readings (ts, source, metric, value)
SELECT now(), 'heatmiser', unnest(%s::text[]), unnest(%s::double precision[])
"""


def hub_ssl_context():
    """The hub uses a self-signed certificate, so don't try to verify it."""
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    return ctx


async def get_live_data():
    """Send GET_LIVE_DATA to the hub and return its decoded reply."""
    command = {"COMMAND": "{'GET_LIVE_DATA':0}", "COMMANDID": 1}
    request = {
        "message_type": "hm_get_command_queue",
        "message": json.dumps({"token": TOKEN, "COMMANDS": [command]}),
    }
    async with websockets.connect(f"wss://{HOST}:4243", ssl=hub_ssl_context(), open_timeout=10) as ws:
        await ws.send(json.dumps(request))
        reply = json.loads(await asyncio.wait_for(ws.recv(), timeout=15))
    return json.loads(reply["response"])


def to_readings(live):
    """Turn the hub's live data into parallel lists of metric names and values."""
    names, values = [], []
    for device in live.get("devices", []):
        if device.get("OFFLINE") or not device.get("THERMOSTAT", True):
            continue
        zone = device.get("ZONE_NAME")
        try:
            temp = float(device["ACTUAL_TEMP"])
            setpoint = float(device["SET_TEMP"])
        except (KeyError, TypeError, ValueError):
            continue
        if not zone or temp > 60:  # a missing sensor reads as 255.255
            continue
        names += [f"room_temp_c:{zone}", f"room_setpoint_c:{zone}", f"room_heat_on:{zone}"]
        values += [temp, setpoint, 1.0 if device.get("HEAT_ON") else 0.0]
    return names, values


def test():
    """Print what would be logged, without touching the database."""
    names, values = to_readings(asyncio.run(get_live_data()))
    for name, value in zip(names, values):
        print(f"{name:45s} {value}")
    print(f"{len(names) // 3} thermostats")


def run():
    import psycopg2  # imported here so --test works without it

    conn = None
    while True:
        started = time.monotonic()
        try:
            names, values = to_readings(asyncio.run(get_live_data()))
            if not names:
                log.warning("No thermostats in the hub's live data")
            else:
                if conn is None or conn.closed:
                    conn = psycopg2.connect(
                        host=os.environ.get("PGHOST", "127.0.0.1"),
                        dbname=os.environ.get("PGDATABASE", "energy"),
                        user=os.environ.get("PGUSER", "energy"),
                    )  # password comes from PGPASSWORD
                with conn, conn.cursor() as cur:
                    cur.execute(INSERT, (names, values))
                log.info("Logged %d thermostats", len(names) // 3)
        except Exception as exc:  # keep running through hub or database hiccups
            log.warning("Poll failed: %s", exc)
            if conn is not None:
                try:
                    conn.close()
                except Exception:
                    pass
                conn = None
        time.sleep(max(1, POLL_SECONDS - (time.monotonic() - started)))


if __name__ == "__main__":
    if not HOST or not TOKEN:
        sys.exit("Set NEOHUB_HOST and NEOHUB_TOKEN first (see heatmiser.env.example)")
    test() if "--test" in sys.argv else run()
