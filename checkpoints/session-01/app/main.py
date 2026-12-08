"""The todo list as a web service (REST API). The todos live in memory only.

Start it with:   uvicorn app.main:app --reload
Then open:       http://localhost:8000/docs
Routes: GET /api/health, GET /api/todos, POST /api/todos
"""
from fastapi import FastAPI

app = FastAPI()


@app.get("/api/health")
def health():
    return {"status": "ok"}


todos = []


@app.get("/api/todos")
def list_todos():
    return todos


@app.post("/api/todos")
def add_todo(title: str):
    todo = {"id": len(todos) + 1, "title": title, "done": False}
    todos.append(todo)
    return todo
