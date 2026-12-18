#!/usr/bin/env python3
"""
TitipJalur Production REST API & SQLite Backend
Zero external dependencies (Python 3 stdlib + sqlite3).
"""

import hashlib
import hmac
import json
import os
import secrets
import sqlite3
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse


DEFAULT_PORT = int(os.environ.get("PORT", "8082"))
DEFAULT_DB_PATH = os.environ.get(
    "TITIPJALUR_DB_PATH",
    os.path.join(os.path.dirname(os.path.abspath(__file__)), "titipjalur.db"),
)

_DB_LOCK = threading.Lock()


def _hash_password(password: str, salt: str | None = None) -> str:
    salt = salt or secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000
    ).hex()
    return f"pbkdf2_sha256${salt}${digest}"


def _verify_password(password: str, stored_hash: str) -> bool:
    parts = stored_hash.split("$")
    if len(parts) != 3 or parts[0] != "pbkdf2_sha256":
        return False
    _, salt, expected_digest = parts
    candidate = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000
    ).hex()
    return hmac.compare_digest(candidate, expected_digest)


def _get_conn(db_path: str) -> sqlite3.Connection:
    conn = sqlite3.connect(db_path, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    return conn


def init_db(db_path: str = DEFAULT_DB_PATH) -> None:
    os.makedirs(os.path.dirname(os.path.abspath(db_path)), exist_ok=True)
    with _DB_LOCK:
        conn = _get_conn(db_path)
        try:
            cur = conn.cursor()
            cur.executescript(
                """
                CREATE TABLE IF NOT EXISTS users (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    email TEXT UNIQUE NOT NULL,
                    password_hash TEXT NOT NULL,
                    role TEXT NOT NULL DEFAULT 'Mahasiswa',
                    nim TEXT,
                    phone_number TEXT,
                    avatar_url TEXT,
                    created_at INTEGER NOT NULL
                );

                CREATE TABLE IF NOT EXISTS errands (
                    id TEXT PRIMARY KEY,
                    item TEXT NOT NULL,
                    pickup TEXT NOT NULL,
                    dropoff TEXT NOT NULL,
                    tip INTEGER NOT NULL,
                    requester TEXT NOT NULL,
                    requester_id TEXT,
                    runner_id TEXT,
                    runner_name TEXT,
                    status TEXT NOT NULL DEFAULT 'open',
                    distance_km REAL NOT NULL DEFAULT 1.0,
                    category TEXT NOT NULL DEFAULT 'Kantin',
                    proof_of_delivery_path TEXT,
                    latitude REAL,
                    longitude REAL,
                    dropoff_latitude REAL,
                    dropoff_longitude REAL,
                    created_at INTEGER NOT NULL
                );

                CREATE TABLE IF NOT EXISTS preferences (
                    user_id TEXT PRIMARY KEY,
                    commuter_radius REAL NOT NULL DEFAULT 3.0,
                    offline_first_mode INTEGER NOT NULL DEFAULT 1,
                    nearby_notifications INTEGER NOT NULL DEFAULT 1,
                    auto_runner_mode INTEGER NOT NULL DEFAULT 0,
                    updated_at INTEGER NOT NULL
                );
                """
            )

            # Seed single default testing account if users table is empty
            cur.execute("SELECT COUNT(*) FROM users")
            if cur.fetchone()[0] == 0:
                cur.execute(
                    """
                    INSERT INTO users (id, name, email, password_hash, role, nim, phone_number, avatar_url, created_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (
                        "usr_mhs_01",
                        "Muhammad Naufal Fahrel",
                        "fahrel.hafiz@student.pradita.ac.id",
                        _hash_password("123456"),
                        "Mahasiswa",
                        "22051204001",
                        "081234567890",
                        None,
                        int(time.time()),
                    ),
                )
                cur.execute(
                    """
                    INSERT OR IGNORE INTO preferences (user_id, commuter_radius, offline_first_mode, nearby_notifications, auto_runner_mode, updated_at)
                    VALUES (?, 3.0, 1, 1, 0, ?)
                    """,
                    ("usr_mhs_01", int(time.time())),
                )

            # Seed initial campus errands if errands table is empty
            cur.execute("SELECT COUNT(*) FROM errands")
            if cur.fetchone()[0] == 0:
                now = int(time.time())
                seed_errands = [
                    (
                        "err_001",
                        "Ayam Geprek Sambal Matah + Es Teh",
                        "Kantin Scientia / Pujasera",
                        "Pradita Tower 1 - Lobby Utama",
                        5000,
                        "Farhan Dwi",
                        "usr_mhs_01",
                        None,
                        None,
                        "open",
                        0.4,
                        "Makanan",
                        None,
                        -6.2584,
                        106.6162,
                        -6.2598,
                        106.6179,
                        now - 500,
                    ),
                    (
                        "err_002",
                        "Cetak Laporan Praktikum & Jilid Mika Biru",
                        "Percetakan & ATK Summarecon Digital Center",
                        "Studio DKV Pradita Lt. 4",
                        7500,
                        "Nadia Az-Zahra",
                        "usr_mhs_01",
                        None,
                        None,
                        "open",
                        0.8,
                        "Dokumen",
                        None,
                        -6.2571,
                        106.6194,
                        -6.2602,
                        106.6182,
                        now - 400,
                    ),
                    (
                        "err_003",
                        "Caramel Macchiato Dingin Less Sugar",
                        "Kopi Kenangan Scientia Square Park",
                        "Perpustakaan Universitas Pradita",
                        4000,
                        "Kevin Pratama",
                        "usr_mhs_01",
                        "usr_mhs_01",
                        "Muhammad Naufal Fahrel",
                        "accepted",
                        0.3,
                        "Minuman",
                        None,
                        -6.2562,
                        106.6151,
                        -6.2596,
                        106.6176,
                        now - 300,
                    ),
                    (
                        "err_004",
                        "Ambil Paket Buku di Pos Scientia Business Park",
                        "Pos Lobby Scientia Business Park",
                        "Apartemen Alloggio Gading Serpong",
                        10000,
                        "Rizky Ramadhan",
                        "usr_mhs_01",
                        None,
                        None,
                        "open",
                        1.2,
                        "Logistik",
                        None,
                        -6.2610,
                        106.6145,
                        -6.2642,
                        106.6118,
                        now - 200,
                    ),
                    (
                        "err_005",
                        "Kabel Converter HDMI to Type-C & Pointer",
                        "Lab Sistem Informasi Universitas Pradita",
                        "Auditorium Utama Pradita Lt. 2",
                        6000,
                        "Siti Sarah",
                        "usr_mhs_01",
                        "usr_mhs_01",
                        "Muhammad Naufal Fahrel",
                        "completed",
                        0.5,
                        "Elektronik",
                        None,
                        -6.2594,
                        106.6184,
                        -6.2601,
                        106.6177,
                        now - 100,
                    ),
                ]
                cur.executemany(
                    """
                    INSERT INTO errands (
                        id, item, pickup, dropoff, tip, requester, requester_id,
                        runner_id, runner_name, status, distance_km, category,
                        proof_of_delivery_path, latitude, longitude,
                        dropoff_latitude, dropoff_longitude, created_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    seed_errands,
                )

            conn.commit()
        finally:
            conn.close()


def _row_to_user(row: sqlite3.Row) -> dict:
    return {
        "id": row["id"],
        "name": row["name"],
        "email": row["email"],
        "role": row["role"],
        "nim": row["nim"],
        "phoneNumber": row["phone_number"],
        "avatarUrl": row["avatar_url"],
    }


def _row_to_errand(row: sqlite3.Row) -> dict:
    data = {
        "id": row["id"],
        "item": row["item"],
        "pickup": row["pickup"],
        "dropoff": row["dropoff"],
        "tip": row["tip"],
        "requester": row["requester"],
        "status": row["status"],
        "distanceKm": row["distance_km"],
        "category": row["category"],
    }
    if row["requester_id"] is not None:
        data["requesterId"] = row["requester_id"]
    if row["runner_id"] is not None:
        data["runnerId"] = row["runner_id"]
    if row["runner_name"] is not None:
        data["runnerName"] = row["runner_name"]
    if row["proof_of_delivery_path"] is not None:
        data["proofOfDeliveryPath"] = row["proof_of_delivery_path"]
    if row["latitude"] is not None:
        data["latitude"] = row["latitude"]
    if row["longitude"] is not None:
        data["longitude"] = row["longitude"]
    if row["dropoff_latitude"] is not None:
        data["dropoffLatitude"] = row["dropoff_latitude"]
    if row["dropoff_longitude"] is not None:
        data["dropoffLongitude"] = row["dropoff_longitude"]
    return data


class TitipJalurAPIHandler(BaseHTTPRequestHandler):
    server_version = "TitipJalurAPI/1.1"

    @property
    def db_path(self) -> str:
        return getattr(self.server, "db_path", DEFAULT_DB_PATH)

    def log_message(self, format: str, *args) -> None:  # noqa: A002
        # Keep stdout clean for structured/concise logs
        pass

    def _send_json(self, status_code: int, payload: object) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header(
            "Access-Control-Allow-Methods", "GET, POST, PATCH, PUT, DELETE, OPTIONS"
        )
        self.send_header(
            "Access-Control-Allow-Headers", "Content-Type, Authorization"
        )
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self) -> dict | None:
        length = int(self.headers.get("Content-Length", "0") or "0")
        if length <= 0:
            return {}
        raw = self.rfile.read(length)
        try:
            data = json.loads(raw.decode("utf-8"))
        except Exception:
            return None
        return data if isinstance(data, dict) else None

    def do_OPTIONS(self) -> None:  # noqa: N802
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header(
            "Access-Control-Allow-Methods", "GET, POST, PATCH, PUT, DELETE, OPTIONS"
        )
        self.send_header(
            "Access-Control-Allow-Headers", "Content-Type, Authorization"
        )
        self.end_headers()

    def do_GET(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/") or "/"
        query = parse_qs(parsed.query)

        if path == "/health" or path == "/api/v1/health":
            self._send_json(
                200,
                {"status": "ok", "service": "titipjalur-api", "version": "1.1.0"},
            )
            return

        if path == "/api/v1/errands":
            user_id = query.get("user_id", [None])[0]
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    if user_id and user_id != "usr_mhs_01":
                        rows = conn.execute(
                            """
                            SELECT * FROM errands
                            WHERE requester_id = ? OR runner_id = ? OR status = 'open'
                            ORDER BY created_at DESC
                            """,
                            (user_id, user_id),
                        ).fetchall()
                    else:
                        rows = conn.execute(
                            "SELECT * FROM errands ORDER BY created_at DESC"
                        ).fetchall()
                    self._send_json(200, [_row_to_errand(r) for r in rows])
                finally:
                    conn.close()
            return

        if path.startswith("/api/v1/preferences/"):
            user_id = path.split("/")[-1]
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT * FROM preferences WHERE user_id = ?", (user_id,)
                    ).fetchone()
                    if row is None:
                        self._send_json(
                            200,
                            {
                                "userId": user_id,
                                "commuterRadius": 3.0,
                                "offlineFirstMode": True,
                                "nearbyNotifications": True,
                                "autoRunnerMode": False,
                            },
                        )
                    else:
                        self._send_json(
                            200,
                            {
                                "userId": row["user_id"],
                                "commuterRadius": row["commuter_radius"],
                                "offlineFirstMode": bool(row["offline_first_mode"]),
                                "nearbyNotifications": bool(
                                    row["nearby_notifications"]
                                ),
                                "autoRunnerMode": bool(row["auto_runner_mode"]),
                            },
                        )
                finally:
                    conn.close()
            return

        self._send_json(404, {"error": "Endpoint tidak ditemukan"})

    def do_POST(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/")
        body = self._read_json()
        if body is None:
            self._send_json(400, {"error": "Payload JSON tidak valid"})
            return

        if path == "/api/v1/errands":
            item = str(body.get("item", "")).strip()
            pickup = str(body.get("pickup", "")).strip()
            dropoff = str(body.get("dropoff", "")).strip()
            requester = str(body.get("requester", "")).strip()
            tip = body.get("tip")
            if not item or not pickup or not dropoff or not requester or not isinstance(tip, (int, float)) or tip < 0:
                self._send_json(400, {"error": "Field titipan wajib tidak lengkap atau tidak valid"})
                return

            errand_id = str(body.get("id") or f"err_{int(time.time() * 1000)}")
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    conn.execute(
                        """
                        INSERT INTO errands (
                            id, item, pickup, dropoff, tip, requester, requester_id,
                            runner_id, runner_name, status, distance_km, category,
                            proof_of_delivery_path, latitude, longitude,
                            dropoff_latitude, dropoff_longitude, created_at
                        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        (
                            errand_id,
                            item,
                            pickup,
                            dropoff,
                            int(tip),
                            requester,
                            body.get("requesterId"),
                            body.get("runnerId"),
                            body.get("runnerName"),
                            str(body.get("status") or "open"),
                            float(body.get("distanceKm") or 1.0),
                            str(body.get("category") or "Kantin"),
                            body.get("proofOfDeliveryPath"),
                            body.get("latitude"),
                            body.get("longitude"),
                            body.get("dropoffLatitude"),
                            body.get("dropoffLongitude"),
                            int(time.time()),
                        ),
                    )
                    conn.commit()
                    row = conn.execute(
                        "SELECT * FROM errands WHERE id = ?", (errand_id,)
                    ).fetchone()
                    self._send_json(201, _row_to_errand(row))
                finally:
                    conn.close()
            return

        if path == "/api/v1/auth/register":
            name = str(body.get("name", "")).strip()
            email = str(body.get("email", "")).strip().lower()
            password = str(body.get("password", ""))
            nim = str(body.get("nim", "")).strip() or None
            role = str(body.get("role", "Mahasiswa")).strip() or "Mahasiswa"
            if not name or not email or len(password) < 6:
                self._send_json(
                    400,
                    {"error": "Nama, email, dan kata sandi minimal 6 karakter wajib diisi"},
                )
                return

            user_id = f"usr_{secrets.token_hex(6)}"
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    existing = conn.execute(
                        "SELECT id FROM users WHERE email = ?", (email,)
                    ).fetchone()
                    if existing is not None:
                        self._send_json(409, {"error": "Email sudah terdaftar"})
                        return
                    conn.execute(
                        """
                        INSERT INTO users (id, name, email, password_hash, role, nim, phone_number, avatar_url, created_at)
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        (
                            user_id,
                            name,
                            email,
                            _hash_password(password),
                            role,
                            nim,
                            body.get("phoneNumber"),
                            None,
                            int(time.time()),
                        ),
                    )
                    conn.commit()
                    row = conn.execute(
                        "SELECT * FROM users WHERE id = ?", (user_id,)
                    ).fetchone()
                    self._send_json(201, {"user": _row_to_user(row)})
                finally:
                    conn.close()
            return

        if path == "/api/v1/auth/login":
            email = str(body.get("email", "")).strip().lower()
            password = str(body.get("password", ""))
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT * FROM users WHERE email = ?", (email,)
                    ).fetchone()
                    if row is None or not _verify_password(
                        password, row["password_hash"]
                    ):
                        self._send_json(
                            401, {"error": "Email atau kata sandi salah"}
                        )
                        return
                    self._send_json(200, {"user": _row_to_user(row)})
                finally:
                    conn.close()
            return

        if path == "/api/v1/auth/reset-password":
            email = str(body.get("email", "")).strip().lower()
            nim = str(body.get("nim", "")).strip()
            new_password = str(body.get("newPassword", ""))
            if not email or not nim or len(new_password) < 6:
                self._send_json(
                    400,
                    {"error": "Email, NIM, dan kata sandi baru minimal 6 karakter wajib diisi"},
                )
                return
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT * FROM users WHERE email = ?", (email,)
                    ).fetchone()
                    if row is None or (row["nim"] or "").strip() != nim:
                        self._send_json(
                            404, {"error": "Kombinasi email dan NIM tidak cocok"}
                        )
                        return
                    conn.execute(
                        "UPDATE users SET password_hash = ? WHERE id = ?",
                        (_hash_password(new_password), row["id"]),
                    )
                    conn.commit()
                    self._send_json(200, {"ok": True})
                finally:
                    conn.close()
            return

        self._send_json(404, {"error": "Endpoint tidak ditemukan"})

    def do_PATCH(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/")
        body = self._read_json()
        if body is None:
            self._send_json(400, {"error": "Payload JSON tidak valid"})
            return

        parts = path.split("/")
        # /api/v1/errands/{id}/accept or /api/v1/errands/{id}/complete
        if len(parts) == 6 and parts[1:4] == ["api", "v1", "errands"]:
            errand_id = parts[4]
            action = parts[5]
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT * FROM errands WHERE id = ?", (errand_id,)
                    ).fetchone()
                    if row is None:
                        self._send_json(404, {"error": "Titipan tidak ditemukan"})
                        return

                    if action == "accept":
                        if row["status"] != "open":
                            self._send_json(
                                409, {"error": "Titipan sudah diambil atau selesai"}
                            )
                            return
                        runner_name = str(body.get("runner") or "Runner").strip()
                        runner_id = body.get("runnerId")
                        conn.execute(
                            "UPDATE errands SET status = 'accepted', runner_name = ?, runner_id = COALESCE(?, runner_id) WHERE id = ?",
                            (runner_name, runner_id, errand_id),
                        )
                    elif action == "complete":
                        if row["status"] != "accepted":
                            self._send_json(
                                409, {"error": "Titipan harus berstatus accepted sebelum selesai"}
                            )
                            return
                        pod_path = body.get("proofOfDeliveryPath")
                        conn.execute(
                            "UPDATE errands SET status = 'completed', proof_of_delivery_path = COALESCE(?, proof_of_delivery_path) WHERE id = ?",
                            (pod_path, errand_id),
                        )
                    else:
                        self._send_json(404, {"error": "Aksi tidak dikenali"})
                        return

                    conn.commit()
                    updated = conn.execute(
                        "SELECT * FROM errands WHERE id = ?", (errand_id,)
                    ).fetchone()
                    self._send_json(200, _row_to_errand(updated))
                finally:
                    conn.close()
            return

        if len(parts) == 5 and parts[1:4] == ["api", "v1", "users"]:
            user_id = parts[4]
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT * FROM users WHERE id = ?", (user_id,)
                    ).fetchone()
                    if row is None:
                        self._send_json(404, {"error": "Pengguna tidak ditemukan"})
                        return
                    conn.execute(
                        """
                        UPDATE users
                        SET name = COALESCE(?, name),
                            role = COALESCE(?, role),
                            nim = COALESCE(?, nim),
                            phone_number = COALESCE(?, phone_number)
                        WHERE id = ?
                        """,
                        (
                            body.get("name"),
                            body.get("role"),
                            body.get("nim"),
                            body.get("phoneNumber"),
                            user_id,
                        ),
                    )
                    conn.commit()
                    updated = conn.execute(
                        "SELECT * FROM users WHERE id = ?", (user_id,)
                    ).fetchone()
                    self._send_json(200, {"user": _row_to_user(updated)})
                finally:
                    conn.close()
            return

        self._send_json(404, {"error": "Endpoint tidak ditemukan"})

    def do_PUT(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/")
        body = self._read_json()
        if body is None:
            self._send_json(400, {"error": "Payload JSON tidak valid"})
            return

        if path.startswith("/api/v1/preferences/"):
            user_id = path.split("/")[-1]
            radius = float(body.get("commuterRadius", 3.0))
            radius = max(0.5, min(5.0, radius))
            offline_first = 1 if body.get("offlineFirstMode", True) else 0
            nearby_notif = 1 if body.get("nearbyNotifications", True) else 0
            auto_runner = 1 if body.get("autoRunnerMode", False) else 0
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    conn.execute(
                        """
                        INSERT INTO preferences (user_id, commuter_radius, offline_first_mode, nearby_notifications, auto_runner_mode, updated_at)
                        VALUES (?, ?, ?, ?, ?, ?)
                        ON CONFLICT(user_id) DO UPDATE SET
                            commuter_radius = excluded.commuter_radius,
                            offline_first_mode = excluded.offline_first_mode,
                            nearby_notifications = excluded.nearby_notifications,
                            auto_runner_mode = excluded.auto_runner_mode,
                            updated_at = excluded.updated_at
                        """,
                        (
                            user_id,
                            radius,
                            offline_first,
                            nearby_notif,
                            auto_runner,
                            int(time.time()),
                        ),
                    )
                    conn.commit()
                    self._send_json(
                        200,
                        {
                            "userId": user_id,
                            "commuterRadius": radius,
                            "offlineFirstMode": bool(offline_first),
                            "nearbyNotifications": bool(nearby_notif),
                            "autoRunnerMode": bool(auto_runner),
                        },
                    )
                finally:
                    conn.close()
            return

        self._send_json(404, {"error": "Endpoint tidak ditemukan"})

    def do_DELETE(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/")
        parts = path.split("/")
        if len(parts) == 5 and parts[1:4] == ["api", "v1", "errands"]:
            errand_id = parts[4]
            with _DB_LOCK:
                conn = _get_conn(self.db_path)
                try:
                    row = conn.execute(
                        "SELECT status FROM errands WHERE id = ?", (errand_id,)
                    ).fetchone()
                    if row is None:
                        self._send_json(404, {"error": "Titipan tidak ditemukan"})
                        return
                    if row["status"] != "open":
                        self._send_json(
                            409,
                            {"error": "Hanya titipan berstatus open yang dapat dibatalkan"},
                        )
                        return
                    conn.execute("DELETE FROM errands WHERE id = ?", (errand_id,))
                    conn.commit()
                    self.send_response(204)
                    self.send_header("Access-Control-Allow-Origin", "*")
                    self.end_headers()
                finally:
                    conn.close()
            return

        self._send_json(404, {"error": "Endpoint tidak ditemukan"})


def create_server(
    host: str = "0.0.0.0",
    port: int = DEFAULT_PORT,
    db_path: str = DEFAULT_DB_PATH,
) -> ThreadingHTTPServer:
    init_db(db_path)
    server = ThreadingHTTPServer((host, port), TitipJalurAPIHandler)
    server.db_path = db_path  # type: ignore[attr-defined]
    return server


if __name__ == "__main__":
    srv = create_server()
    print(f"TitipJalur REST API listening on http://0.0.0.0:{DEFAULT_PORT} (db={DEFAULT_DB_PATH})")
    srv.serve_forever()
