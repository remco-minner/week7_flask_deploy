# Docker image voor flask_app_login (gebaseerd op Lab 6.5.10)
FROM python:3.12-slim

COPY ./requirements.txt /home/login_app/
RUN pip install --no-cache-dir -r /home/login_app/requirements.txt

COPY ./static /home/login_app/static/
COPY ./templates /home/login_app/templates/
COPY ./flask_app_login.py /home/login_app/

# user.db wordt aangemaakt in de werkmap
WORKDIR /home/login_app
EXPOSE 5555
CMD ["python", "flask_app_login.py"]
