#!/usr/bin/env python3
"""Airports for «دعاء السفر» at the airport (owner 2026-11-30).

Source: OurAirports (https://ourairports.com/data/), whose data is released to the public domain.
Keeps airports with scheduled flights and an IATA code (large and medium), as
apps/mobile/assets/content/airports.v1.json: [iata, lat, lng, radius km]. Large airports get a 3 km circle,
medium ones 2 km (the phone's own position is city-level, so the circle covers the terminals and the field).

  python3 tools/airports_build.py            # download and write
  python3 tools/airports_build.py --check    # the file is well formed
"""
import csv
import io
import json
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "apps/mobile/assets/content/airports.v1.json"
URL = "https://davidmegginson.github.io/ourairports-data/airports.csv"
RADIUS = {"large_airport": 3, "medium_airport": 2}


def build(raw: str) -> dict:
    rows = []
    for r in csv.DictReader(io.StringIO(raw)):
        if r["type"] not in RADIUS or r["scheduled_service"] != "yes" or not r["iata_code"]:
            continue
        rows.append(
            [r["iata_code"], round(float(r["latitude_deg"]), 3), round(float(r["longitude_deg"]), 3), RADIUS[r["type"]]]
        )
    rows.sort(key=lambda a: a[0])
    return {
        "version": 1,
        "source": "OurAirports (ourairports.com), public domain",
        "airports": rows,
    }


def check() -> None:
    d = json.loads(OUT.read_text(encoding="utf-8"))
    a = d["airports"]
    assert len(a) > 2000, len(a)
    codes = {x[0] for x in a}
    for c in ["CAI", "JED", "MED", "RUH", "DXB", "IST", "LHR"]:
        assert c in codes, c
    for x in a:
        assert -90 <= x[1] <= 90 and -180 <= x[2] <= 180 and x[3] in (2, 3), x
    print(f"airports: {len(a)} ok")


if __name__ == "__main__":
    if "--check" in sys.argv:
        check()
        sys.exit(0)
    src = sys.argv[1] if len(sys.argv) > 1 else None
    raw = Path(src).read_text(encoding="utf-8") if src else urllib.request.urlopen(URL).read().decode("utf-8")
    OUT.write_text(json.dumps(build(raw), separators=(",", ":"), ensure_ascii=False) + "\n", encoding="utf-8")
    check()
