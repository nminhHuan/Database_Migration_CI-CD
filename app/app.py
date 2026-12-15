import json
import os
import boto3
from flask import Flask, jsonify, request
import psycopg2

app = Flask(__name__)

AWS_REGION = os.environ.get("AWS_REGION", "us-east-1")
SECRET_ID = os.environ.get("DB_SECRET_ID", "db-migration-cicd/dev/db")


def get_db_config():
    """Fetch DB connection details from AWS Secrets Manager at runtime."""
    client = boto3.client("secretsmanager", region_name=AWS_REGION)
    resp = client.get_secret_value(SecretId=SECRET_ID)
    return json.loads(resp["SecretString"])


def get_connection():
    cfg = get_db_config()
    return psycopg2.connect(
        host=cfg["host"],
        port=int(cfg.get("port", 5432)),
        dbname=cfg["dbname"],
        user=cfg["username"],
        password=cfg["password"],
        connect_timeout=5,
    )


@app.route("/health", methods=["GET"])
def health():
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1;")
        return jsonify({"status": "ok", "secret_id": SECRET_ID}), 200
    except Exception as exc:
        return jsonify({"status": "error", "detail": str(exc)}), 500


@app.route("/items", methods=["GET"])
def list_items():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id, name, created_at FROM items ORDER BY id DESC LIMIT 50;")
            rows = cur.fetchall()
    return jsonify([{"id": r[0], "name": r[1], "created_at": r[2].isoformat()} for r in rows]), 200


@app.route("/items", methods=["POST"])
def create_item():
    payload = request.get_json(silent=True) or {}
    name = (payload.get("name") or "").strip()
    if not name:
        return jsonify({"error": "name is required"}), 400
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("INSERT INTO items (name) VALUES (%s) RETURNING id, name, created_at;", (name,))
            row = cur.fetchone()
        conn.commit()
    return jsonify({"id": row[0], "name": row[1], "created_at": row[2].isoformat()}), 201


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
