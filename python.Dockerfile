FROM python:3.10

RUN pip install --no-cache-dir pandas

WORKDIR /app
