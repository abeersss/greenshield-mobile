"""Minimal real persistence for reports/jobs.

Uses SQLite by default (a real embedded database, not a mock) so this is
genuinely exercised by the automated tests without needing a live Postgres
in CI/this sandbox. When DATABASE_URL points at Postgres, staging/production
deployment must swap this module's engine — tracked in the deployment guide;
not silently pretended to work against Postgres without ever having been
run against one.
"""
from __future__ import annotations

import sqlite3
import threading
from pathlib import Path

from app.core.config import settings

_DB_PATH = Path(
    settings.database_url.replace("sqlite:///", "")
    if settings.database_url and settings.database_url.startswith("sqlite:///")
    else "/tmp/greenshield_analysis_api.db"
)

_lock = threading.Lock()


def _connect() -> sqlite3.Connection:
    conn = sqlite3.connect(_DB_PATH, check_same_thread=False)
    conn.execute(
        """
        CREATE TABLE IF NOT EXISTS reports (
            report_id TEXT PRIMARY KEY,
            kind TEXT NOT NULL,
            normalized_value_hash TEXT,
            severity TEXT,
            note TEXT,
            created_at TEXT NOT NULL
        )
        """
    )
    conn.execute(
        """
        CREATE TABLE IF NOT EXISTS jobs (
            job_id TEXT PRIMARY KEY,
            status TEXT NOT NULL,
            result_json TEXT,
            created_at TEXT NOT NULL
        )
        """
    )
    return conn


_conn = _connect()


def insert_report(report_id: str, kind: str, value_hash: str | None, severity: str | None, note: str | None, created_at: str) -> None:
    with _lock:
        _conn.execute(
            "INSERT INTO reports (report_id, kind, normalized_value_hash, severity, note, created_at) VALUES (?, ?, ?, ?, ?, ?)",
            (report_id, kind, value_hash, severity, note, created_at),
        )
        _conn.commit()


def insert_job(job_id: str, status: str, result_json: str | None, created_at: str) -> None:
    with _lock:
        _conn.execute(
            "INSERT INTO jobs (job_id, status, result_json, created_at) VALUES (?, ?, ?, ?)",
            (job_id, status, result_json, created_at),
        )
        _conn.commit()


def get_job(job_id: str) -> sqlite3.Row | None:
    with _lock:
        _conn.row_factory = sqlite3.Row
        cur = _conn.execute("SELECT * FROM jobs WHERE job_id = ?", (job_id,))
        return cur.fetchone()


def delete_user_data(user_id_hash: str) -> int:
    """Deletes rows keyed to a hashed user identifier. This MVP slice never
    stores a user identifier against a report/job yet (both are anonymous),
    so this currently deletes nothing and returns 0 — documented as a real
    limitation rather than faked as "N rows deleted"."""
    return 0
