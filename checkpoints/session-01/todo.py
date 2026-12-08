"""A todo list in the terminal. The todos are saved in todos.json.

Run it like this:
    python todo.py add "Call the candidate"
    python todo.py list
"""
import json
import sys
from pathlib import Path

FILE = Path("todos.json")


def load():
    if FILE.exists():
        return json.loads(FILE.read_text())
    return []


def save(todos):
    FILE.write_text(json.dumps(todos, indent=2))


def add(title):
    todos = load()
    todos.append({"title": title, "done": False})
    save(todos)
    print(f"Added: {title}")


def show():
    todos = load()
    if not todos:
        print("Nothing to do.")
    for number, todo in enumerate(todos, start=1):
        mark = "x" if todo["done"] else " "
        print(f"{number}. [{mark}] {todo['title']}")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "add":
        add(" ".join(sys.argv[2:]))
    elif len(sys.argv) == 2 and sys.argv[1] == "list":
        show()
    else:
        print('Usage: python todo.py add "something" | python todo.py list')
