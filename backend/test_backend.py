#!/usr/bin/env python3
"""Integration tests for TitipJalur REST API + SQLite backend."""

import json
import os
import tempfile
import threading
import unittest
import urllib.error
import urllib.request

from server import create_server


class BackendApiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tmp_dir = tempfile.TemporaryDirectory()
        cls.db_path = os.path.join(cls.tmp_dir.name, "test.db")
        cls.server = create_server(host="127.0.0.1", port=0, db_path=cls.db_path)
        cls.port = cls.server.server_address[1]
        cls.base_url = f"http://127.0.0.1:{cls.port}"
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls) -> None:
        cls.server.shutdown()
        cls.server.server_close()
        cls.tmp_dir.cleanup()

    def _req(self, method: str, path: str, body: dict | None = None) -> tuple[int, object]:
        data = json.dumps(body).encode("utf-8") if body is not None else None
        headers = {"Content-Type": "application/json"} if body is not None else {}
        req = urllib.request.Request(
            f"{self.base_url}{path}", data=data, headers=headers, method=method
        )
        try:
            with urllib.request.urlopen(req) as resp:
                raw = resp.read().decode("utf-8")
                return resp.status, json.loads(raw) if raw else None
        except urllib.error.HTTPError as err:
            raw = err.read().decode("utf-8")
            return err.code, json.loads(raw) if raw else None

    def test_01_health_and_seeded_login(self) -> None:
        status, data = self._req("GET", "/health")
        self.assertEqual(status, 200)
        self.assertEqual(data["status"], "ok")

        status, login = self._req(
            "POST",
            "/api/v1/auth/login",
            {"email": "fahrel.hafiz@student.pradita.ac.id", "password": "123456"},
        )
        self.assertEqual(status, 200)
        self.assertEqual(login["user"]["id"], "usr_mhs_01")

        status, bad = self._req(
            "POST",
            "/api/v1/auth/login",
            {"email": "fahrel.hafiz@student.pradita.ac.id", "password": "wrong"},
        )
        self.assertEqual(status, 401)

    def test_02_errand_crud_lifecycle(self) -> None:
        status, items = self._req("GET", "/api/v1/errands")
        self.assertEqual(status, 200)
        self.assertGreaterEqual(len(items), 5)

        status, created = self._req(
            "POST",
            "/api/v1/errands",
            {
                "item": "Es Kopi Susu Pradita",
                "pickup": "Kopi Kenangan SBP",
                "dropoff": "Lobby Gedung A",
                "tip": 8000,
                "requester": "Muhammad Naufal Fahrel",
                "requesterId": "usr_mhs_01",
                "category": "Minuman",
            },
        )
        self.assertEqual(status, 201)
        eid = created["id"]
        self.assertEqual(created["status"], "open")

        status, accepted = self._req(
            "PATCH", f"/api/v1/errands/{eid}/accept", {"runner": "Bima"}
        )
        self.assertEqual(status, 200)
        self.assertEqual(accepted["status"], "accepted")

        status, completed = self._req(
            "PATCH", f"/api/v1/errands/{eid}/complete", {}
        )
        self.assertEqual(status, 200)
        self.assertEqual(completed["status"], "completed")


if __name__ == "__main__":
    unittest.main()
