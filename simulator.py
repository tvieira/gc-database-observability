#!/usr/bin/env python3
"""
Database traffic simulator for Grafana Cloud Database Observability.

- 5 different users, 10 tables (e-commerce schema) in both MySQL and PostgreSQL.
- Fires one query every 2 seconds, indefinitely, until interrupted (Ctrl+C).
- Prints every executed query in the format: (engine) (query) (user)
"""

import os
import random
import re
import signal
import sys
import time
from datetime import datetime, timedelta

import pymysql
import psycopg2
import psycopg2.extensions

USERS = ["alice", "bob", "charlie", "diana", "eve"]
PASSWORD = "password123"

MYSQL_HOST = os.environ.get("MYSQL_HOST", "127.0.0.1")
MYSQL_PORT = int(os.environ.get("MYSQL_PORT", "3306"))
MYSQL_DB = os.environ.get("MYSQL_DB", "shop")

PG_HOST = os.environ.get("PG_HOST", "127.0.0.1")
PG_PORT = int(os.environ.get("PG_PORT", "5432"))
PG_DB = os.environ.get("PG_DB", "shop")

INTERVAL_SECONDS = float(os.environ.get("INTERVAL_SECONDS", "0.18"))

# Paramstyles: PyMySQL uses %s, psycopg2 uses %s — same tokens, different engines.
# Each query is (sql, params_builder). params_builder returns a tuple of values.
QUERIES = [
    (
        "SELECT COUNT(*) FROM customers",
        lambda: (),
    ),
    (
        "SELECT id, email, first_name, last_name FROM customers WHERE id = %s",
        lambda: (random.randint(1, 200),),
    ),
    (
        "SELECT id, name, price FROM products ORDER BY price DESC LIMIT %s",
        lambda: (random.choice([10, 20, 50]),),
    ),
    (
        "SELECT c.id, c.email, a.city, a.state FROM customers c "
        "JOIN addresses a ON c.id = a.customer_id WHERE a.state = %s",
        lambda: (random.choice(["TX", "WA", "CO", "FL", "MA"]),),
    ),
    (
        "SELECT p.name, SUM(oi.quantity) AS total_sold FROM products p "
        "JOIN order_items oi ON p.id = oi.product_id "
        "GROUP BY p.name ORDER BY total_sold DESC LIMIT 10",
        lambda: (),
    ),
    (
        "SELECT o.id, o.total, c.email FROM orders o "
        "JOIN customers c ON o.customer_id = c.id WHERE o.status = %s",
        lambda: (random.choice(["pending", "paid", "shipped", "delivered"]),),
    ),
    (
        "SELECT AVG(rating) FROM reviews WHERE product_id = %s",
        lambda: (random.randint(1, 150),),
    ),
    (
        "SELECT COUNT(*), status FROM orders GROUP BY status",
        lambda: (),
    ),
    (
        "SELECT p.name, p.price, i.quantity FROM products p "
        "LEFT JOIN inventory i ON p.id = i.product_id WHERE i.quantity < %s",
        lambda: (random.choice([10, 50, 100]),),
    ),
    (
        "SELECT * FROM products WHERE category_id IN "
        "(SELECT id FROM categories WHERE parent_id = %s)",
        lambda: (random.choice([1, 4]),),
    ),
    (
        "SELECT o.id, o.total, COUNT(oi.id) AS items FROM orders o "
        "JOIN order_items oi ON o.id = oi.order_id "
        "WHERE o.created_at > %s GROUP BY o.id, o.total ORDER BY items DESC LIMIT 20",
        lambda: ((datetime.now() - timedelta(days=30)).strftime("%Y-%m-%d %H:%M:%S"),),
    ),
    (
        "SELECT r.rating, r.comment, c.email FROM reviews r "
        "JOIN customers c ON r.customer_id = c.id WHERE r.product_id = %s ORDER BY r.created_at DESC",
        lambda: (random.randint(1, 150),),
    ),
    (
        "INSERT INTO orders (customer_id, status, total) VALUES (%s, %s, %s)",
        lambda: (
            random.randint(1, 200),
            "pending",
            round(random.uniform(20, 500), 2),
        ),
    ),
    (
        "INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES (%s, %s, %s, %s)",
        lambda: (
            random.randint(1, 150),
            random.randint(1, 200),
            random.randint(1, 5),
            random.choice(["Nice", "Meh", "Loved it", "Not for me", "Great"]),
        ),
    ),
    (
        "INSERT INTO payments (order_id, amount, method, status) VALUES (%s, %s, %s, %s)",
        lambda: (
            random.randint(1, 300),
            round(random.uniform(20, 500), 2),
            random.choice(["credit_card", "paypal", "bank_transfer"]),
            "pending",
        ),
    ),
    (
        "UPDATE inventory SET quantity = quantity - 1 WHERE product_id = %s AND quantity > 0",
        lambda: (random.randint(1, 150),),
    ),
    (
        "UPDATE orders SET status = %s WHERE id = %s",
        lambda: (
            random.choice(["paid", "shipped", "delivered"]),
            random.randint(1, 300),
        ),
    ),
    (
        "UPDATE products SET price = price * %s WHERE category_id = %s",
        lambda: (
            round(random.uniform(0.95, 1.05), 2),
            random.randint(1, 10),
        ),
    ),
    (
        "DELETE FROM reviews WHERE rating = %s AND created_at < %s",
        lambda: (
            1,
            (datetime.now() - timedelta(days=365)).strftime("%Y-%m-%d %H:%M:%S"),
        ),
    ),
]


class MysqlClient:
    engine = "mysql"

    def __init__(self, user: str):
        self.user = user
        self.conn = pymysql.connect(
            host=MYSQL_HOST,
            port=MYSQL_PORT,
            user=user,
            password=PASSWORD,
            database=MYSQL_DB,
            autocommit=True,
            connect_timeout=10,
        )

    def execute(self, sql: str, params: tuple):
        with self.conn.cursor() as cur:
            cur.execute(sql, params)
            if cur.description:
                cur.fetchall()

    def close(self):
        try:
            self.conn.close()
        except Exception:
            pass


class PostgresClient:
    engine = "postgres"

    def __init__(self, user: str):
        self.user = user
        self.conn = psycopg2.connect(
            host=PG_HOST,
            port=PG_PORT,
            user=user,
            password=PASSWORD,
            dbname=PG_DB,
            connect_timeout=10,
        )
        self.conn.set_isolation_level(
            psycopg2.extensions.ISOLATION_LEVEL_AUTOCOMMIT
        )

    def execute(self, sql: str, params: tuple):
        with self.conn.cursor() as cur:
            cur.execute(sql, params)
            if cur.description:
                cur.fetchall()

    def close(self):
        try:
            self.conn.close()
        except Exception:
            pass


def build_clients():
    clients = {"mysql": {}, "postgres": {}}
    for user in USERS:
        clients["mysql"][user] = MysqlClient(user)
        clients["postgres"][user] = PostgresClient(user)
    return clients


def reconnect(clients, engine: str, user: str):
    try:
        clients[engine][user].close()
    except Exception:
        pass
    ctor = MysqlClient if engine == "mysql" else PostgresClient
    clients[engine][user] = ctor(user)


_whitespace_re = re.compile(r"\s+")


def format_query(sql: str) -> str:
    return _whitespace_re.sub(" ", sql).strip()


def run():
    stopping = {"flag": False}

    def _stop(_sig, _frm):
        stopping["flag"] = True

    signal.signal(signal.SIGINT, _stop)
    signal.signal(signal.SIGTERM, _stop)

    print("Connecting to MySQL and PostgreSQL for all 5 users...", flush=True)
    clients = build_clients()
    print("Connected. Simulator running (Ctrl+C to stop).\n", flush=True)

    engines = ["mysql", "postgres"]

    while not stopping["flag"]:
        for engine in engines:
            user = random.choice(USERS)
            sql, params_builder = random.choice(QUERIES)
            params = params_builder()

            ts = datetime.now().strftime("%H:%M:%S")
            print(
                f"{ts} ({engine}) ({format_query(sql)}) ({user})",
                flush=True,
            )

            try:
                clients[engine][user].execute(sql, params)
            except (pymysql.err.OperationalError, pymysql.err.InterfaceError,
                    psycopg2.OperationalError, psycopg2.InterfaceError) as e:
                print(f"  ! connection lost ({engine}/{user}): {e}. reconnecting...",
                      flush=True)
                try:
                    reconnect(clients, engine, user)
                except Exception as e2:
                    print(f"  ! reconnect failed: {e2}", flush=True)
            except Exception as e:
                print(f"  ! query error: {e}", flush=True)

        for _ in range(int(INTERVAL_SECONDS * 10)):
            if stopping["flag"]:
                break
            time.sleep(0.1)

    print("\nShutting down...", flush=True)
    for engine_clients in clients.values():
        for c in engine_clients.values():
            c.close()


if __name__ == "__main__":
    try:
        run()
    except KeyboardInterrupt:
        sys.exit(0)
