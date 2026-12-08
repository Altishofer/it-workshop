"""The todo list as a web service (REST API). The todos live in memory only.

Start it with:   ADMIN_KEY=demo uvicorn app.main:app --reload
Then open:       http://localhost:8000/docs
"""
import logging
import os
import secrets

from fastapi import FastAPI, HTTPException, Security
from fastapi.security import APIKeyHeader
from pydantic import BaseModel, Field

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("todo")

app = FastAPI(title="Todo API")


class NewTodo(BaseModel):
    title: str = Field(min_length=1, max_length=200)


class TodoUpdate(BaseModel):
    done: bool


class Todo(BaseModel):
    id: int
    title: str
    done: bool = False


todos: list[Todo] = []


def find(todo_id: int) -> Todo:
    for todo in todos:
        if todo.id == todo_id:
            return todo
    log.warning("Todo %s not found", todo_id)
    raise HTTPException(status_code=404, detail=f"Todo {todo_id} not found")


# Authorization: only whoever knows the admin key may delete all todos.
# The key comes from the environment variable ADMIN_KEY, never from the code.
# Without ADMIN_KEY nobody may do it.
api_key = APIKeyHeader(name="X-API-Key", auto_error=False)


def require_admin(key: str | None = Security(api_key)):
    expected = os.environ.get("ADMIN_KEY")
    if not expected or not key or not secrets.compare_digest(key, expected):
        log.warning("Refused: wrong or missing API key")
        raise HTTPException(status_code=401, detail="Wrong or missing API key")


@app.get("/api/health")
def health():
    return {"status": "ok"}


@app.get("/api/todos", response_model=list[Todo])
def list_todos():
    return todos


@app.post("/api/todos", status_code=201, response_model=Todo)
def add_todo(new: NewTodo):
    todo = Todo(id=max((t.id for t in todos), default=0) + 1, title=new.title)
    todos.append(todo)
    log.info("Added todo %s", todo.id)
    return todo


@app.patch("/api/todos/{todo_id}", response_model=Todo)
def update_todo(todo_id: int, update: TodoUpdate):
    todo = find(todo_id)
    todo.done = update.done
    log.info("Todo %s done=%s", todo.id, todo.done)
    return todo


@app.delete("/api/todos/{todo_id}", status_code=204)
def delete_todo(todo_id: int):
    todos.remove(find(todo_id))
    log.info("Deleted todo %s", todo_id)


@app.delete("/api/todos", status_code=204, dependencies=[Security(require_admin)])
def delete_all_todos():
    count = len(todos)
    todos.clear()
    log.info("Deleted all %s todos", count)
