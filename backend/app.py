import os
import time
import redis
import psycopg2
from flask import Flask, jsonify
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

REDIS_HOST = os.getenv("REDIS_HOST", "localhost")
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_NAME = os.getenv("DB_NAME", "inventory_db")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASS = os.getenv("DB_PASS", "password")

def get_redis_connection():
    try:
        r = redis.Redis(host=REDIS_HOST, port=6379, db=0, socket_timeout=5)
        r.ping() # Cek ping
        return True, "Terhubung ke Redis!"
    except redis.ConnectionError:
        return False, "Gagal konek ke Redis (Apakah Redis sudah jalan?)"
    
def get_db_connection():
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASS
        )
        conn.close()
        return True, "Terhubung ke PostgreSQL!"
    except Exception as e:
        return False, f"Gagal konek ke DB: {str(e)}"
    
@app.route('/')
def home():
    # Cek kesehatan service dependencies
    redis_status, redis_msg = get_redis_connection()
    db_status, db_msg = get_db_connection()

    status_code = 200 if (redis_status and db_status) else 500

    return jsonify({
        "service": "Backend Inventory API",
        "status": "Online",
        "dependencies": {
            "redis": redis_msg,
            "database": db_msg
        }
    }), status_code

if __name__ == '__main__':
    # Debug mode on biar enak developnya
    app.run(host='0.0.0.0', port=5000, debug=True)