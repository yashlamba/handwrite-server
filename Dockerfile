FROM python:3.11-slim-bookworm

WORKDIR /app

ENV PORT=5000

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    ffmpeg \
    fontforge \
    git \
    libsm6 \
    libxext6 \
    potrace \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install --upgrade pip setuptools wheel

COPY requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt

RUN git clone --depth 1 --branch main https://github.com/yashlamba/handwrite \
    && python -m pip install --no-cache-dir -e handwrite

COPY . .

CMD ["gunicorn", "app:create_app()", "--log-level", "debug", "--timeout", "90", "--workers", "2", "--max-requests", "20", "--config", "config.py"]
