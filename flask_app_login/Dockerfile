# Docker image voor flask_app_login (gebaseerd op Lab 6.5.10)
FROM python:3.12-slim

# sqlite3-CLI om de database te bekijken: docker exec -it login_app sqlite3 /data/user.db
RUN apt-get update && apt-get install -y --no-install-recommends sqlite3 && rm -rf /var/lib/apt/lists/*

COPY ./requirements.txt /home/login_app/
RUN pip install --no-cache-dir -r /home/login_app/requirements.txt

COPY ./static /home/login_app/static/
COPY ./templates /home/login_app/templates/
COPY ./flask_app_login.py /home/login_app/

WORKDIR /home/login_app

# Database in een volume: users blijven bewaard als de container verwijderd/vervangen wordt
# Starten met: docker run -d --name login_app -p 5555:5555 -v login_db:/data <image>
ENV DB_PATH=/data/user.db
VOLUME /data
EXPOSE 5555
CMD ["python", "flask_app_login.py"]
