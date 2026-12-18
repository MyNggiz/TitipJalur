FROM python:3.12-slim

WORKDIR /app
COPY server.py /app/server.py

ENV PORT=8082
ENV TITIPJALUR_DB_PATH=/data/titipjalur.db

RUN mkdir -p /data
EXPOSE 8082

CMD ["python3", "/app/server.py"]
