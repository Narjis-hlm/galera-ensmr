
import mariadb
import time
import uuid
import csv
import os
from datetime import datetime

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3307,
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD"),
    "database": "ha_test",
    "connect_timeout": 5,
}

INTERVAL = 2
CSV_FILE = "insertions_log.csv"

def log_result(request_id, status, details):
    file_exists = os.path.isfile(CSV_FILE)
    with open(CSV_FILE, "a", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        if not file_exists:
            writer.writerow(["timestamp", "request_id", "status", "details"])
        writer.writerow([datetime.now().isoformat(), request_id, status, details])

def insert_record():
    request_id = str(uuid.uuid4())
    connection = None

    try:
        connection = mariadb.connect(**DB_CONFIG)
        cursor = connection.cursor()
        cursor.execute(
            """
            INSERT INTO continuous_inserts (request_id, node_source)
            VALUES (?, ?)
            """,
            (request_id, "HAProxy")
        )
        connection.commit()
        log_result(request_id, "SUCCESS", "Commit confirmed")
        print(f"[SUCCESS] {request_id}", flush=True)

    except mariadb.Error as error:
        log_result(request_id, "ERROR", str(error))
        print(f"[ERROR] {request_id} : {error}", flush=True)

    finally:
        if connection:
            connection.close()

def main():
    print("Démarrage des insertions continues...", flush=True)
    print("Appuyez sur CTRL+C pour arrêter.", flush=True)

    while True:
        insert_record()
        time.sleep(INTERVAL)

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nArrêt du programme.")

