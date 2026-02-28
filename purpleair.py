#!/usr/bin/env python3
"""
Purple Air pollution lookup by city and state.

Usage:
    python purpleair.py "Austin, TX"
    python purpleair.py "Los Angeles, CA"

Requires a Purple Air API key (free):
    1. Sign up at https://develop.purpleair.com
    2. Create an API key with READ access
    3. Export it: export PURPLEAIR_API_KEY="your-key-here"
"""

import argparse
import math
import os
import sys
import requests

PURPLEAIR_BASE = "https://api.purpleair.com/v1"
NOMINATIM_URL  = "https://nominatim.openstreetmap.org/search"
SEARCH_RADIUS_KM = 15  # search within this radius of city center

# EPA PM2.5 -> AQI breakpoints: (pm_lo, pm_hi, aqi_lo, aqi_hi, category, emoji)
AQI_BREAKPOINTS = [
    (0.0,   12.0,   0,   50, "Good",                          "🟢"),
    (12.1,  35.4,  51,  100, "Moderate",                      "🟡"),
    (35.5,  55.4, 101,  150, "Unhealthy for Sensitive Groups", "🟠"),
    (55.5, 150.4, 151,  200, "Unhealthy",                     "🔴"),
    (150.5,250.4, 201,  300, "Very Unhealthy",                 "🟣"),
    (250.5,350.4, 301,  400, "Hazardous",                     "🟤"),
    (350.5,500.4, 401,  500, "Hazardous",                     "🟤"),
]


def pm25_to_aqi(pm25: float) -> tuple[int, str, str]:
    """Convert PM2.5 concentration to AQI using EPA formula."""
    pm25 = round(pm25, 1)
    for pm_lo, pm_hi, aqi_lo, aqi_hi, category, emoji in AQI_BREAKPOINTS:
        if pm_lo <= pm25 <= pm_hi:
            aqi = round((aqi_hi - aqi_lo) / (pm_hi - pm_lo) * (pm25 - pm_lo) + aqi_lo)
            return aqi, category, emoji
    # Beyond scale
    return 500, "Hazardous", "🟤"


def geocode(city: str, state: str) -> tuple[float, float]:
    """Resolve city+state to (lat, lng) using OpenStreetMap Nominatim (no key needed)."""
    query = f"{city}, {state}, USA"
    resp = requests.get(
        NOMINATIM_URL,
        params={"q": query, "format": "json", "limit": 1},
        headers={"User-Agent": "purpleair-cli/1.0"},
        timeout=10,
    )
    resp.raise_for_status()
    results = resp.json()
    if not results:
        print(f"Error: Could not geocode '{query}'. Check the city/state spelling.")
        sys.exit(1)
    lat = float(results[0]["lat"])
    lng = float(results[0]["lon"])
    display = results[0].get("display_name", query)
    return lat, lng, display


def bounding_box(lat: float, lng: float, radius_km: float) -> tuple[float, float, float, float]:
    """Return (nwlat, nwlng, selat, selng) bounding box around a point."""
    lat_delta = radius_km / 111.0
    lng_delta = radius_km / (111.0 * math.cos(math.radians(lat)))
    return (
        lat + lat_delta,   # NW lat
        lng - lng_delta,   # NW lng
        lat - lat_delta,   # SE lat
        lng + lng_delta,   # SE lng
    )


def fetch_sensors(api_key: str, nwlat: float, nwlng: float, selat: float, selng: float) -> list[dict]:
    """Query Purple Air for outdoor sensors within a bounding box."""
    fields = "name,pm2.5_atm,pm2.5_atm_a,pm2.5_atm_b,pm2.5_24hour,pm10.0,temperature,humidity"
    resp = requests.get(
        f"{PURPLEAIR_BASE}/sensors",
        headers={"X-API-Key": api_key},
        params={
            "fields":  fields,
            "location_type": 0,   # outdoor only
            "nwlat":   nwlat,
            "nwlng":   nwlng,
            "selat":   selat,
            "selng":   selng,
        },
        timeout=15,
    )
    if resp.status_code == 403:
        print("Error: Invalid or unauthorized API key.")
        print("Get a free key at https://develop.purpleair.com")
        sys.exit(1)
    resp.raise_for_status()
    data = resp.json()

    field_names = data.get("fields", [])
    raw_sensors  = data.get("data", [])

    sensors = []
    for row in raw_sensors:
        sensors.append(dict(zip(field_names, row)))
    return sensors


def average_pm25(sensors: list[dict]) -> tuple[float, float]:
    """Return (current_avg, 24h_avg) across sensors, filtering out bad readings."""
    current_vals, daily_vals = [], []
    for s in sensors:
        # Cross-validate A/B channels — skip sensor if they differ by >5 µg/m³ or >30%
        a = s.get("pm2.5_atm_a")
        b = s.get("pm2.5_atm_b")
        if a is not None and b is not None:
            if abs(a - b) > 5 and abs(a - b) / max(a, b, 0.01) > 0.30:
                continue  # sensor channels disagree — skip
        cur = s.get("pm2.5_atm")
        if cur is not None and 0 <= cur <= 1000:
            current_vals.append(cur)
        d24 = s.get("pm2.5_24hour")
        if d24 is not None and 0 <= d24 <= 1000:
            daily_vals.append(d24)

    cur_avg = sum(current_vals) / len(current_vals) if current_vals else None
    day_avg = sum(daily_vals)   / len(daily_vals)   if daily_vals   else None
    return cur_avg, day_avg


def main():
    parser = argparse.ArgumentParser(
        description="Look up air quality for a city using Purple Air sensors.",
        epilog='Example: python purpleair.py "Austin, TX"',
    )
    parser.add_argument(
        "location",
        help='City and state in quotes, e.g. "Austin, TX" or "Portland, Oregon"',
    )
    parser.add_argument(
        "--radius", type=int, default=SEARCH_RADIUS_KM,
        help=f"Search radius in km (default: {SEARCH_RADIUS_KM})",
    )
    parser.add_argument(
        "--key", default=os.environ.get("PURPLEAIR_API_KEY"),
        help="Purple Air API key (or set PURPLEAIR_API_KEY env var)",
    )
    args = parser.parse_args()

    if not args.key:
        print("Error: No Purple Air API key found.")
        print("  1. Get a free key at https://develop.purpleair.com")
        print("  2. export PURPLEAIR_API_KEY='your-key-here'")
        print("  3. Or pass it with: --key YOUR_KEY")
        sys.exit(1)

    # Parse "City, State"
    if "," not in args.location:
        print("Error: Location must be in 'City, State' format, e.g. \"Austin, TX\"")
        sys.exit(1)
    city, state = [p.strip() for p in args.location.split(",", 1)]

    print(f"\nLooking up air quality for: {city}, {state}")
    print("─" * 50)

    # Geocode
    print("  Geocoding location...", end=" ", flush=True)
    lat, lng, display_name = geocode(city, state)
    print("done")

    # Fetch sensors
    nwlat, nwlng, selat, selng = bounding_box(lat, lng, args.radius)
    print(f"  Querying Purple Air sensors within {args.radius}km...", end=" ", flush=True)
    sensors = fetch_sensors(args.key, nwlat, nwlng, selat, selng)
    print(f"found {len(sensors)}")

    if not sensors:
        print(f"\nNo Purple Air sensors found within {args.radius}km of {city}, {state}.")
        print(f"Try increasing the radius: --radius {args.radius * 2}")
        sys.exit(0)

    # Compute averages
    cur_pm25, day_pm25 = average_pm25(sensors)

    print()
    print(f"  Location : {display_name.split(',')[0]}, {state}")
    print(f"  Coords   : {lat:.4f}, {lng:.4f}")
    print(f"  Sensors  : {len(sensors)} outdoor sensors within {args.radius}km")
    print()

    if cur_pm25 is not None:
        aqi, category, emoji = pm25_to_aqi(cur_pm25)
        print(f"  {emoji}  Current Air Quality")
        print(f"      AQI      : {aqi}")
        print(f"      PM2.5    : {cur_pm25:.1f} µg/m³")
        print(f"      Category : {category}")
    else:
        print("  Current PM2.5: unavailable")

    if day_pm25 is not None:
        aqi24, cat24, emoji24 = pm25_to_aqi(day_pm25)
        print()
        print(f"  {emoji24}  24-Hour Average")
        print(f"      AQI      : {aqi24}")
        print(f"      PM2.5    : {day_pm25:.1f} µg/m³")
        print(f"      Category : {cat24}")

    # Temperature & humidity from first valid sensor
    temps = [s["temperature"] for s in sensors if s.get("temperature") is not None]
    humids = [s["humidity"] for s in sensors if s.get("humidity") is not None]
    if temps:
        avg_f = sum(temps) / len(temps)
        avg_c = (avg_f - 32) * 5 / 9
        print(f"\n  Temp     : {avg_f:.0f}°F / {avg_c:.0f}°C (sensor avg)")
    if humids:
        print(f"  Humidity : {sum(humids)/len(humids):.0f}%")

    print()


if __name__ == "__main__":
    main()
