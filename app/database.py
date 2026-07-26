import mysql.connector
from flask import current_app


def get_db():
    """
    Opens a new MySQL connection using credentials loaded from .env.
    Each call returns a fresh connection — for this project we
    open/close per query rather than pooling.
    """
    conn = mysql.connector.connect(
        host=current_app.config['MYSQL_HOST'],
        user=current_app.config['MYSQL_USER'],
        password=current_app.config['MYSQL_PASSWORD'],
        database=current_app.config['MYSQL_DATABASE']
    )
    return conn
