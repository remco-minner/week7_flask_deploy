FROM python:3.12-slim
WORKDIR /home/week7_flask_app_login
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 5555
CMD ["python", "flask_app_login.py"]
