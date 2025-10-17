# Folosim Python 3.11 slim pentru mărime redusă
FROM python:3.11-slim

# Setăm directorul de lucru
WORKDIR /app

# Instalăm dependențele de sistem necesare
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    make \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copiem requirements.txt din compiler și instalăm dependențele Python
COPY compiler/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiem ÎNTREGUL cod din compiler (toate fișierele Python)
COPY compiler/ .

# Creăm directoarele necesare
RUN mkdir -p /app/outputs /app/logs /app/static

# Copiem fișierele statice din web (HTML, CSS, JS)
COPY web/static/ /app/static/

# Expunem portul 5000
EXPOSE 5000

# Setăm variabilele de mediu
ENV FLASK_APP=main.py \
    FLASK_ENV=production \
    PYTHONPATH=/app

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:5000/health || exit 1

# Comandă pentru pornirea aplicației cu Gunicorn pentru producție
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--timeout", "120", "--log-level", "debug", "main:app"]
