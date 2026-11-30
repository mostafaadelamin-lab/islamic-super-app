#!/usr/bin/env python3
"""Bus/microbus stations and passenger ports for «هل أنت مسافر؟» (owner 2026-11-30).

Source: OpenStreetMap (© OpenStreetMap contributors, ODbL 1.0), amenity=bus_station and
amenity=ferry_terminal in the Arab League countries, fetched with the Overpass query below (one file per
country, <ISO>.json). Places whose name says resort/hotel/beach/club/marina are left out (hotel boats, not
travel). Writes apps/mobile/assets/content/stations.v1.json: [osm id, lat, lng, radius km, kind] where kind is
"b" (bus / microbus station, 0.25 km) or "p" (port, 0.4 km). Airports are in airports.v1.json.

Only named bus stations are kept. A port is a place a sea or lake crossing of at least 20 km starts from: the
route=ferry ways (second query, <dir>-ferry/<ISO>.json) of that length, and the ferry terminal within 1.5 km of
one of their ends (else the end itself). This leaves out Nile crossings, water buses and water taxis.
The website gets the same list with the airports (apps/web/scripts/prepare-content.mjs).

  [out:json];area["ISO3166-1"="EG"][admin_level=2]->.a;
  (nwr["amenity"="bus_station"](area.a);nwr["amenity"="ferry_terminal"](area.a););out center tags;

  [out:json];area["ISO3166-1"="EG"][admin_level=2]->.a;way["route"="ferry"](area.a);out geom;

  python3 tools/stations_build.py <dir with EG.json SA.json ...> <dir with the ferry EG.json ...>
  python3 tools/stations_build.py --check
"""
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "apps/mobile/assets/content/stations.v1.json"
FERRY_MIN_KM = 20
TERMINAL_NEAR_KM = 1.5
COUNTRIES = "EG SA AE KW QA BH OM YE JO PS LB SY IQ SD LY TN DZ MA MR SO DJ KM".split()
BAD = re.compile(r"resort|hotel|beach|club|golf|marina|diving|dive|yacht|فندق|منتجع|قرية|شاطئ|نادي", re.I)
KIND = {"bus_station": ("b", 0.25), "ferry_terminal": ("p", 0.4)}


def km(lat1, lng1, lat2, lng2):
    r = math.radians
    a = math.sin(r(lat2 - lat1) / 2) ** 2 + math.cos(r(lat1)) * math.cos(r(lat2)) * math.sin(r(lng2 - lng1) / 2) ** 2
    return 6371 * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def ferry_ends(ferry: Path) -> list:
    """The two ends of every ferry route of at least FERRY_MIN_KM, as (id, lat, lng)."""
    ends = []
    for cc in COUNTRIES:
        f = ferry / f"{cc}.json"
        if not f.exists():
            continue
        for e in json.loads(f.read_text(encoding="utf-8"))["elements"]:
            g = e.get("geometry") or []
            if len(g) < 2:
                continue
            length = sum(km(a["lat"], a["lon"], b["lat"], b["lon"]) for a, b in zip(g, g[1:]))
            if length < FERRY_MIN_KM:
                continue
            ends.append((f"f{e['id']}a", g[0]["lat"], g[0]["lon"]))
            ends.append((f"f{e['id']}b", g[-1]["lat"], g[-1]["lon"]))
    return ends


def build(src: Path, ferry: Path) -> dict:
    seen, rows, terminals = set(), [], []
    for cc in COUNTRIES:
        f = src / f"{cc}.json"
        for e in json.loads(f.read_text(encoding="utf-8"))["elements"]:
            t = e.get("tags", {})
            kind = KIND.get(t.get("amenity"))
            lat = e.get("lat", e.get("center", {}).get("lat"))
            lng = e.get("lon", e.get("center", {}).get("lon"))
            if not kind or lat is None:
                continue
            name = " ".join(v for k, v in t.items() if k.startswith("name"))
            if BAD.search(name):
                continue
            oid = e["type"][0] + str(e["id"])
            if oid in seen:
                continue
            seen.add(oid)
            if kind[0] == "p":
                terminals.append((oid, lat, lng))
                continue
            if not name.strip():
                continue
            rows.append([oid, round(lat, 4), round(lng, 4), kind[1], kind[0]])
    ports = []
    for eid, lat, lng in ferry_ends(ferry):
        near = [t for t in terminals if km(lat, lng, t[1], t[2]) <= TERMINAL_NEAR_KM]
        p = min(near, key=lambda t: km(lat, lng, t[1], t[2])) if near else (eid, lat, lng)
        if any(q[0] == p[0] or km(q[1], q[2], p[1], p[2]) < 1.0 for q in ports):
            continue
        ports.append(p)
    rows += [[oid, round(lat, 4), round(lng, 4), KIND["ferry_terminal"][1], "p"] for oid, lat, lng in ports]
    rows.sort(key=lambda r: (r[1], r[2]))
    return {
        "version": 1,
        "source": "© OpenStreetMap contributors (ODbL 1.0), openstreetmap.org/copyright",
        "countries": COUNTRIES,
        "stations": rows,
    }


def check() -> None:
    d = json.loads(OUT.read_text(encoding="utf-8"))
    s = d["stations"]
    assert len(s) > 2000, len(s)
    assert {r[4] for r in s} == {"b", "p"}
    for r in s:
        assert -90 <= r[1] <= 90 and -180 <= r[2] <= 180 and r[3] in (0.25, 0.4), r
    print(f"stations: {len(s)} ok")


if __name__ == "__main__":
    if "--check" in sys.argv:
        check()
        sys.exit(0)
    data = build(Path(sys.argv[1]), Path(sys.argv[2]))
    OUT.write_text(json.dumps(data, separators=(",", ":"), ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"stations {sum(r[4] == 'b' for r in data['stations'])}, ports {sum(r[4] == 'p' for r in data['stations'])}")
    check()
