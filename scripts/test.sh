#!/usr/bin/env bash
# End-to-end test van beide apps vanaf eender welke client.
# Gebruik: ./scripts/test.sh [host] [poort flask_app] [poort flask_app_login]
# Voorbeeld intern:  ./scripts/test.sh 192.168.10.10
# Voorbeeld extern:  ./scripts/test.sh <ip-router-buitenkant>
HOST="${1:-127.0.0.1}"
P1="${2:-5050}"
P2="${3:-5555}"
fail=0

check() {  # check <omschrijving> <verwachte tekst> <curl-argumenten...>
    local name="$1" expect="$2"; shift 2
    if curl -sk --max-time 10 "$@" | grep -q "$expect"; then
        echo "OK    $name"
    else
        echo "FOUT  $name"; fail=1
    fi
}

echo "== Test flask_app op http://$HOST:$P1"
check "/"        "Week 7"          "http://$HOST:$P1/"
check "/time"    "date-time"       "http://$HOST:$P1/time"
check "/map"     "leaflet"         "http://$HOST:$P1/map"
check "/weather" "weerbericht"     "http://$HOST:$P1/weather"

echo "== Test flask_app_login op https://$HOST:$P2"
U="test_$(date +%s)"
check "index"         "Login App"                 "https://$HOST:$P2/"
check "signup v1"     "signup successful"         -X POST -F "username=$U" -F "password=geheim123" "https://$HOST:$P2/signup/v1"
check "login v1"      "login successful"          -X POST -F "username=$U" -F "password=geheim123" "https://$HOST:$P2/login/v1"
check "signup v2"     "signup successful"         -X POST -F "username=$U" -F "password=geheim123" "https://$HOST:$P2/signup/v2"
check "login v2"      "login successful"          -X POST -F "username=$U" -F "password=geheim123" "https://$HOST:$P2/login/v2"
check "fout wachtwoord" "Invalid"                 -X POST -F "username=$U" -F "password=fout"      "https://$HOST:$P2/login/v2"

[ $fail = 0 ] && echo "== ALLE TESTS OK" || { echo "== ER ZIJN FOUTEN"; exit 1; }
