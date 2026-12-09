FROM python:3.12-slim
WORKDIR /home/week7_flask_app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 5050
CMD ["python", "flask_app.py"]
