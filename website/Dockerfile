# ==========================================
# TAPGYR 1: Gurnamak we Paketleri Ýyynamak (Builder)
# ==========================================
FROM python:3.11-alpine AS builder

# Python-yň terminala loglary çalt çykarmagy we .pyc faýllary döretmezligi üçin
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Alpine-da käbir Python paketleri (Psycopg2, Pillow we ş.m.) üçin gerek bolan Linux gurallary
RUN apk add --no-cache gcc musl-dev postgresql-dev jpeg-dev zlib-dev libffi-dev

# Gerekli kitaphanalaryň sanawyny göçürýäris
COPY requirements.txt .

# Paketleri wagtlaýyn 'wheels' görnüşinde ýyynaýarys (Sazlamalary çaltlaşdyrmak üçin)
RUN pip install --no-cache-dir --upgrade pip \
    && pip wheel --no-cache-dir --no-deps --wheel-dir /app/wheels -r requirements.txt


# ==========================================
# TAPGYR 2: Janly Gurşaw (Final Image)
# ==========================================
FROM python:3.11-alpine

WORKDIR /app

# Diňe iň esasy bolan işlediş kitaphanalaryny gurnaýarys (Artykmaç gurallar öçürilýär)
RUN apk add --no-cache libpq jpeg zlib libffi

# Birinji tapgyrda taýýarlanan Python paketlerini göçürip alýarys
COPY --from=builder /app/wheels /wheels
COPY --from=builder /app/requirements.txt .

# Paketleri serwere gurnaýarys
RUN pip install --no-cache-dir pip --upgrade \
    && pip install --no-cache-dir --no-index --find-links=/wheels -r requirements.txt

# Taslamaňyzyň ähli kodlaryny Docker-iň içine göçürýäris
COPY . .
