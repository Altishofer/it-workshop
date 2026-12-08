"""The todo list as a web service (REST API), now stored in a database.

Start it with:   uvicorn app.main:app --reload
Then open:       http://localhost:8000/docs
"""
from contextlib import asynccontextmanager
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import create_schema, get_session
from app.models import Todo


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
        raise HTTPException(status_code=404, detail=f"Todo {todo_id} not found")
    return todo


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
    return todo


@app.patch("/api/todos/{todo_id}", response_model=TodoOut)
def update_todo(todo_id: int, update: TodoUpdate, db: DB):
    todo = find(db, todo_id)
    todo.done = update.done
    db.commit()
    db.refresh(todo)
    return todo


@app.delete("/api/todos/{todo_id}", status_code=204)
def delete_todo(todo_id: int, db: DB):
    db.delete(find(db, todo_id))
    db.commit()
