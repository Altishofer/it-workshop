"""The todo list as a web service (REST API), now stored in a database.

Start it with:   uvicorn app.main:app --reload
Then open:       http://localhost:8000/docs
"""
import logging
import os
import secrets
from contextlib import asynccontextmanager
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, Security
from fastapi.security import APIKeyHeader
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import delete, select
from sqlalchemy.orm import Session

from app.db import create_schema, get_session
from app.models import Todo

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("todo")


@asynccontextmanager
async def lifespan(app: FastAPI):
    create_schema()
    yield


app = FastAPI(title="Todo API", lifespan=lifespan)

DB = Annotated[Session, Depends(get_session)]


class NewTodo(BaseModel):
    title: str = Field(min_length=1, max_length=200)


class TodoUpdate(BaseModel):
    done: bool


class TodoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    title: str
    done: bool


def find(db: Session, todo_id: int) -> Todo:
    todo = db.get(Todo, todo_id)
    if todo is None:
        log.warning("Todo %s not found", todo_id)
        raise HTTPException(status_code=404, detail=f"Todo {todo_id} not found")
    return todo


# Authorization: only whoever knows the admin key may delete all todos.
# The key comes from the environment variable ADMIN_KEY, never from the code.
# Without ADMIN_KEY (as in the cloud) nobody may do it.
api_key = APIKeyHeader(name="X-API-Key", auto_error=False)


def require_admin(key: str | None = Security(api_key)):
    expected = os.environ.get("ADMIN_KEY")
    if not expected or not key or not secrets.compare_digest(key, expected):
        log.warning("Refused: wrong or missing API key")
        raise HTTPException(status_code=401, detail="Wrong or missing API key")


@app.get("/api/health")
def health():
    return {"status": "ok"}


@app.get("/api/todos", response_model=list[TodoOut])
def list_todos(db: DB, q: str | None = None):
    query = select(Todo).order_by(Todo.id)
    if q:
        # The mapper sends q as a separate value, never glued into the SQL text,
        # so a search like  ' OR 1=1--  is only text (no SQL injection).
        query = query.where(Todo.title.contains(q))
    return db.scalars(query).all()


@app.post("/api/todos", status_code=201, response_model=TodoOut)
def add_todo(new: NewTodo, db: DB):
    todo = Todo(title=new.title, done=False)
    db.add(todo)
    db.commit()
    db.refresh(todo)
    log.info("Added todo %s", todo.id)
    return todo


@app.patch("/api/todos/{todo_id}", response_model=TodoOut)
def update_todo(todo_id: int, update: TodoUpdate, db: DB):
    todo = find(db, todo_id)
    todo.done = update.done
    db.commit()
    db.refresh(todo)
    log.info("Todo %s done=%s", todo.id, todo.done)
    return todo


@app.delete("/api/todos/{todo_id}", status_code=204)
def delete_todo(todo_id: int, db: DB):
    db.delete(find(db, todo_id))
    db.commit()
    log.info("Deleted todo %s", todo_id)


@app.delete("/api/todos", status_code=204, dependencies=[Security(require_admin)])
def delete_all_todos(db: DB):
    count = db.execute(delete(Todo)).rowcount
    db.commit()
    log.info("Deleted all %s todos", count)
