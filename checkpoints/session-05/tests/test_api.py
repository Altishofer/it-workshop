"""Automatic tests for the todo API (unit tests).

Run them with:   pytest
Each test starts with an empty database, so the tests never disturb each other.
"""
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.db import Base, get_session
from app.main import app


@pytest.fixture
def client():
    engine = create_engine(
        "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
    )
    Base.metadata.create_all(engine)
    TestSession = sessionmaker(bind=engine)

    def test_session():
        with TestSession() as session:
            yield session

    app.dependency_overrides[get_session] = test_session
    yield TestClient(app)
    app.dependency_overrides.clear()


def test_health_says_ok(client):
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_add_then_list_returns_the_todo(client):
    client.post("/api/todos", json={"title": "Read CV"})
    todos = client.get("/api/todos").json()
    assert [todo["title"] for todo in todos] == ["Read CV"]
    assert todos[0]["done"] is False


def test_done_changes_the_status(client):
    todo = client.post("/api/todos", json={"title": "Book room"}).json()
    response = client.patch(f"/api/todos/{todo['id']}", json={"done": True})
    assert response.status_code == 200
    assert response.json()["done"] is True


def test_delete_removes_the_todo(client):
    todo = client.post("/api/todos", json={"title": "Send offer"}).json()
    assert client.delete(f"/api/todos/{todo['id']}").status_code == 204
    assert client.get("/api/todos").json() == []


def test_delete_missing_todo_returns_404(client):
    response = client.delete("/api/todos/999")
    assert response.status_code == 404


def test_empty_title_is_rejected_with_422(client):
    response = client.post("/api/todos", json={"title": ""})
    assert response.status_code == 422


def test_search_treats_sql_as_plain_text(client):
    client.post("/api/todos", json={"title": "Read CV"})
    response = client.get("/api/todos", params={"q": "' OR 1=1--"})
    assert response.json() == []


def test_delete_all_needs_the_admin_key(client, monkeypatch):
    monkeypatch.setenv("ADMIN_KEY", "demo")
    client.post("/api/todos", json={"title": "Read CV"})
    assert client.delete("/api/todos").status_code == 401
    assert client.delete("/api/todos", headers={"X-API-Key": "wrong"}).status_code == 401
    assert client.delete("/api/todos", headers={"X-API-Key": "demo"}).status_code == 204
    assert client.get("/api/todos").json() == []
