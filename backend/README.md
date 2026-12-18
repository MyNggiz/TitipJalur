# TitipJalur Backend API

Zero-dependency REST API + SQLite backend untuk aplikasi **TitipJalur**.

## Menjalankan Secara Lokal

```bash
python3 backend/server.py
```

Default berjalan di `http://0.0.0.0:8082` dengan database SQLite di `backend/titipjalur.db`.

### Variabel Lingkungan
- `PORT`: port HTTP server (default `8082`)
- `TITIPJALUR_DB_PATH`: lokasi file SQLite (default `backend/titipjalur.db`)

## Deploy dengan Docker

```bash
docker build -t titipjalur-api ./backend
docker run -d -p 8082:8082 -v titipjalur_data:/data titipjalur-api
```

## Menyambungkan Flutter ke URL Backend Deploy

```bash
flutter build web --release --dart-define=API_BASE_URL=https://api-anda.example.com/api/v1
flutter build apk --release --dart-define=API_BASE_URL=https://api-anda.example.com/api/v1
```
