"""Connection to the database.

Locally the app uses SQLite, a database that is just one file (todos.db).
In Docker and in AWS it uses PostgreSQL, a database server.
"""
import os

from sqlalchemy import URL, create_engine, text
from sqlalchemy.orm import DeclarativeBase, sessionmaker


def database_url():
    if os.environ.get("DATABASE_URL"):
        return os.environ["DATABASE_URL"]
    if os.environ.get("DB_HOST"):
        # In AWS the password comes from the secrets store, so it is never written in code.
        return URL.create(
            "postgresql+psycopg",
            username=os.environ["DB_USER"],
            password=os.environ["DB_PASSWORD"],
            host=os.environ["DB_HOST"],
            port=int(os.environ.get("DB_PORT", "5432")),
            database=os.environ.get("DB_NAME", "todo"),
        )
    return "sqlite:///./todos.db"


engine = create_engine(database_url(), pool_pre_ping=True)
SessionLocal = sessionmaker(bind=engine)


class Base(DeclarativeBase):
    pass


def create_schema():
    """Create the tables if they are missing.

    Several copies of the app can start at the same moment. On PostgreSQL a lock
    makes sure only one of them creates the tables; the others wait and then see
    that the tables already exist.
    """
    from app import models  # noqa: F401  (registers the tables)

    with engine.begin() as conn:
        if conn.dialect.name == "postgresql":
            conn.execute(text("SELECT pg_advisory_xact_lock(4242)"))
        Base.metadata.create_all(conn)


def get_session():
    with SessionLocal() as session:
        yield session
