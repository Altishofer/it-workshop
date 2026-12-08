# The recipe for the API's container image.
# Build:  docker build -t todo-api .     Run:  docker compose up
FROM python:3.12-slim

# Do not run the app as the all-powerful root user.
RUN useradd --create-home app
WORKDIR /srv

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app

USER app
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')"
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers"]
