# Uitvoeren: python -m pytest test_flask_app.py   (of: python test_flask_app.py)
from unittest.mock import patch, Mock
import requests
from flask_app import microweb_app

client = microweb_app.test_client()


def test_pages():
    for path in ["/", "/time", "/map"]:
        assert client.get(path).status_code == 200


def test_weather_ok():
    fake = Mock(json=lambda: {"current": {"time": "2026-12-08T20:30", "temperature_2m": 6.1,
                                          "relative_humidity_2m": 88, "wind_speed_10m": 12.4,
                                          "weather_code": 3}})
    with patch("flask_app.requests.get", return_value=fake):
        html = client.get("/weather").get_data(as_text=True)
    assert "6.1" in html and "12.4" in html


def test_weather_no_internet():
    with patch("flask_app.requests.get", side_effect=requests.ConnectionError("geen netwerk")):
        r = client.get("/weather")
    assert r.status_code == 200 and "niet beschikbaar" in r.get_data(as_text=True)


if __name__ == "__main__":
    test_pages(); test_weather_ok(); test_weather_no_internet()
    print("Alle tests OK")
