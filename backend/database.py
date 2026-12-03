import mysql.connector
from flask import current_app

def get_connection():
    return mysql.connector.connect(**current_app.config["DB_CONFIG"])

def rows(cursor):
    result = cursor.fetchall()
    if not result or isinstance(result[0], dict):
        return result
    return [dict(zip(cursor.column_names, item)) for item in result]

def row(cursor):
    result = cursor.fetchone()
    if result is None or isinstance(result, dict):
        return result
    return dict(zip(cursor.column_names, result))
