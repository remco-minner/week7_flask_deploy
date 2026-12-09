# Docker image voor flask_app (gebaseerd op Lab 6.2.7, slide 49)
# Vaste basis-image i.p.v. python:latest: reproduceerbaar en kleiner (slim)
FROM python:3.12-slim

# Eerst alleen requirements: deze laag blijft in de cache zolang requirements.txt niet wijzigt
COPY ./requirements.txt /home/microweb_app/
RUN pip install --no-cache-dir -r /home/microweb_app/requirements.txt

COPY ./static /home/microweb_app/static/
COPY ./templates /home/microweb_app/templates/
COPY ./flask_app.py /home/microweb_app/

EXPOSE 5050
CMD ["python", "/home/microweb_app/flask_app.py"]
