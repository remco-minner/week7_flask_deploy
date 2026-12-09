# Week 7 – Automated Deployment of Flask Applications

Twee Flask-applicaties die automatisch vanuit GitHub op een Linux-server worden geïnstalleerd en gestart in een Python virtual environment (venv).

| App | Poort | Protocol | Functies |
|---|---|---|---|
| `flask_app` | 5050 | HTTP | datum en tijd (`/`, `/time`), landkaart (`/map`, Leaflet + OpenStreetMap), weerbericht (`/weather`, Open-Meteo API) |
| `flask_app_login` | 5555 | HTTPS (self-signed) | signup en login: v1 = plaintext wachtwoord (onveilig, ter demonstratie), v2 = SHA-256-hash; SQLite-database `user.db` |

## Structuur

```
flask_app/              app 1 + requirements.txt + Dockerfile
flask_app_login/        app 2 + requirements.txt + Dockerfile
scripts/prep.sh         server voorbereiden: pakketten, folders, venv, dependencies
scripts/start.sh        oude instanties stoppen, beide apps starten in de venv, health check
scripts/deploy.sh       vanaf de LABVM: git clone/pull + prep.sh + start.sh via SSH
scripts/test.sh         end-to-end test van beide apps vanaf eender welke client
```

## Vereisten

- Server: Ubuntu 24.04 (Python 3.11 of nieuwer) met SSH-toegang, internettoegang (GitHub, PyPI, Open-Meteo) en `sudo`
- Beheerstation (LABVM): `git`, `ssh`, `curl`; SSH-sleutel op GitHub (origin via SSH) en op de server (`ssh-copy-id`)
- Server: eigen SSH-sleutel als read-only Deploy key op de GitHub-repo

## Dependencies

De `requirements.txt`-bestanden bevatten vaste versies, gemaakt met `pip freeze` in een venv per app (bron).
Op de server (doel) installeert `pip install -r requirements.txt` exact dezelfde versies: reproduceerbare deployment.

## Manuele installatie (venv)

```bash
git clone git@github.com:<gebruiker>/week7_flask_deploy.git
cd week7_flask_deploy
python3 -m venv venv
source venv/bin/activate
pip install -r flask_app/requirements.txt -r flask_app_login/requirements.txt
cd flask_app && python flask_app.py                  # terminal 1
cd flask_app_login && python flask_app_login.py      # terminal 2
```

Openen: `http://<server>:5050` en `https://<server>:5555` (certificaatwaarschuwing accepteren).

## Geautomatiseerde deployment

Vanaf de LABVM, in deze repository:

```bash
./scripts/deploy.sh <gebruiker>@<server> [ssh-poort]
```

Dat doet op de server:
1. de laatste versie ophalen (`git clone` de eerste keer, daarna `git pull`) in `~/week7_flask_deploy`
2. `scripts/prep.sh`: pakketten controleren, `logs/` aanmaken, `venv/` aanmaken, dependencies installeren
3. `scripts/start.sh`: oude processen stoppen, beide apps starten, controleren dat ze antwoorden

Logs op de server: `~/week7_flask_deploy/logs/`.

## Testen

```bash
./scripts/test.sh <server-ip> [poort-flask_app] [poort-flask_app_login]
```

Test alle pagina's van `flask_app` en signup/login v1 en v2 van `flask_app_login`.

## Netwerk en security

- Apps luisteren op `0.0.0.0` (alle interfaces).
- Firewall op de server: `sudo ufw allow 22/tcp; sudo ufw allow 5050/tcp; sudo ufw allow 5555/tcp; sudo ufw enable`
- Achter een router: Dynamic NAT (PAT) voor internettoegang van de server, Static PAT (port forwarding) voor 22, 5050 en 5555 van buitenaf.
- Bekende beperkingen (educatief): SHA-256 zonder salt (beter: `werkzeug.security.generate_password_hash`), `/delete/all` zonder authenticatie, Flask-ontwikkelserver (productie: gunicorn), self-signed certificaat.
