import os
import time
import configparser
import pymysql

from prometheus_client import start_http_server, Gauge

CONFIG_FILE = "/cfg/.my.cnf"
EXPORTER_PORT = 9200
INTERVAL = 15

NODES = ["galera1", "galera2", "galera3"]

cluster_size = Gauge(
    "galera_wsrep_cluster_size",
    "Number of nodes in the Galera cluster",
    ["node"]
)

ready = Gauge(
    "galera_wsrep_ready",
    "Whether the Galera node is ready",
    ["node"]
)

connected = Gauge(
    "galera_wsrep_connected",
    "Whether the Galera node is connected",
    ["node"]
)

synced = Gauge(
    "galera_wsrep_synced",
    "Whether the Galera node is synchronized",
    ["node"]
)

exporter_up = Gauge(
    "galera_exporter_up",
    "Whether the exporter can connect to the MariaDB node",
    ["node"]
)


def read_config():
    config = configparser.ConfigParser()
    if not config.read(CONFIG_FILE):
        raise RuntimeError(f"Cannot read {CONFIG_FILE}")

    return config["client"]


def collect_node(node, credentials):
    connection = None

    try:
        connection = pymysql.connect(
            host=node,
            port=3306,
            user=credentials["user"],
            password=credentials["password"],
            connect_timeout=5
        )

        with connection.cursor() as cursor:
            cursor.execute("SHOW GLOBAL STATUS WHERE Variable_name IN "
                           "('wsrep_cluster_size', 'wsrep_ready', "
                           "'wsrep_connected', 'wsrep_local_state_comment')")

            status = {row[0].lower(): row[1] for row in cursor.fetchall()}

        cluster_size.labels(node).set(float(status.get("wsrep_cluster_size", 0)))
        ready.labels(node).set(1 if status.get("wsrep_ready") == "ON" else 0)
        connected.labels(node).set(
            1 if status.get("wsrep_connected") == "ON" else 0
        )
        synced.labels(node).set(
            1 if status.get("wsrep_local_state_comment") == "Synced" else 0
        )

        exporter_up.labels(node).set(1)

    except Exception as error:
        print(f"Error collecting {node}: {error}", flush=True)
        exporter_up.labels(node).set(0)

    finally:
        if connection:
            connection.close()


if __name__ == "__main__":
    credentials = read_config()
    start_http_server(EXPORTER_PORT)

    print(f"Galera exporter listening on port {EXPORTER_PORT}", flush=True)

    while True:
        for node in NODES:
            collect_node(node, credentials)

        time.sleep(INTERVAL)
