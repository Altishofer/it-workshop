"""The todo list as a web service (REST API).

Start it with:   uvicorn app.main:app --reload
Then open:       http://localhost:8000/docs
"""
import json
from pathlib import Path

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

FILE = Path("todos.json")

app = FastAPI(title="Todo API")


class NewTodo(BaseModel):
    title: str = Field(min_length=1, max_length=200)


class TodoUpdate(BaseModel):
    done: bool


def load():
    if FILE.exists():
        return json.loads(FILE.read_text())
    return []


def save(todos):
    FILE.write_text(json.dumps(todos, indent=2))


def find(todos, todo_id):
    for todo in todos:
        if todo["id"] == todo_id:
            return todo
    raise HTTPException(status_code=404, detail=f"Todo {todo_id} not found")


@app.get("/api/health")
def health():
    return {"status": "ok"}


@app.get("/api/todos")
def list_todos():
    return load()


@app.post("/api/todos", status_code=201)
def add_todo(new: NewTodo):
    todos = load()
    todo = {"id": max((t["id"] for t in todos), default=0) + 1, "title": new.title, "done": False}
    todos.append(todo)
    save(todos)
    return todo


@app.patch("/api/todos/{todo_id}")
def update_todo(todo_id: int, update: TodoUpdate):
    todos = load()
    todo = find(todos, todo_id)
    todo["done"] = update.done
    save(todos)
    return todo


@app.delete("/api/todos/{todo_id}", status_code=204)
def delete_todo(todo_id: int):
    todos = load()
    todos.remove(find(todos, todo_id))
    save(todos)
