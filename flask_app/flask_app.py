from flask import Flask, render_template, request
import datetime
import requests

microweb_app = Flask(__name__)

# Standaardlocatie: Brussel (overschrijfbaar met ?lat=..&lon=..)
DEFAULT_LAT, DEFAULT_LON = 50.85, 4.35


@microweb_app.route("/")
def main():
    return render_template("index.html", datetime_now=datetime.datetime.now())


@microweb_app.route("/time")
def time():
    return render_template("time.html")


@microweb_app.route("/map")
def map():
    return render_template("map.html")


@microweb_app.route("/weather")
def weather():
    lat = request.args.get("lat", DEFAULT_LAT, type=float)
    lon = request.args.get("lon", DEFAULT_LON, type=float)
    try:
        # Open-Meteo: gratis weer-API, geen API-key nodig
        r = requests.get(
            "https://api.open-meteo.com/v1/forecast",
            params={
                "latitude": lat,
                "longitude": lon,
                "current": "temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code",
                "timezone": "Europe/Brussels",
            },
            timeout=5,
        )
        r.raise_for_status()
        current = r.json()["current"]
        error = None
    except (requests.RequestException, KeyError, ValueError) as e:
        # Server zonder internet (bv. CML zonder external connector) mag niet crashen
        current, error = None, str(e)
    return render_template("weather.html", lat=lat, lon=lon, current=current, error=error)


if __name__ == "__main__":
    microweb_app.run(host="0.0.0.0", port=5050)
