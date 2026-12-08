# Session 1: A REST API

**Time:** 1 hour. **Start:** an empty `work/` folder. **Result:** `work/app/main.py`, a small web service that keeps todos in memory.

## Videos

- [What is an API? (in 3 minutes)](https://www.youtube.com/watch?v=s7wmiS2mSXY) (MuleSoft).
- [What is a REST API?](https://www.youtube.com/watch?v=lsMQRaeKNDk) (IBM Technology).
- [Bash in 100 Seconds](https://www.youtube.com/watch?v=I4EWvMFj37g) and [Python in 100 Seconds](https://www.youtube.com/watch?v=x7X9w_GIm1s) (Fireship, about 2 minutes each). See [Videos](../videos.md).

## Goals

- You type commands in the **terminal** (the text window where you type commands); the language you type in is **Bash**.
- You set up a **virtual environment** (`.venv`): a separate box of installed packages for one project.
- You build a **backend** service with an **API** (application programming interface: a fixed way for programs to talk to each other), using **FastAPI**, a Python **framework** (a toolkit that does the routine work).
- You know the **REST** style: addresses (URLs) name things, **HTTP** methods say what to do (GET read, POST add).
- You see that data kept only **in memory** is gone when the program stops.

## Exercise

1. Open your Codespace and the terminal (menu **Terminal → New Terminal**). Look around:
   ```bash
   pwd          # where am I?
   ls           # what is in this folder?
   ```
2. Create the virtual environment and install FastAPI into it:
   ```bash
   python -m venv .venv                   # the box: a hidden folder .venv
   source .venv/bin/activate              # step in; the prompt starts with (.venv)
   pip install fastapi "uvicorn[standard]"
   ```
3. Create the app folder and the first, smallest web service:
   ```bash
   cd work
   mkdir app
   touch app/__init__.py app/main.py
   ```
   Open `work/app/main.py` in the editor and type:
   ```python
   from fastapi import FastAPI

   app = FastAPI()


   @app.get("/api/health")
   def health():
       return {"status": "ok"}
   ```
4. Start it and leave it running:
   ```bash
   uvicorn app.main:app --reload
   ```
   Open port 8000 in the browser (Codespaces shows a link) and add `/api/health` to the address: the answer is **JSON** (JavaScript Object Notation, a text format for data). Then go to `/docs`: **Swagger**, a page FastAPI writes for you that lists every route and lets you try it.
5. Add the todo list, kept in memory. Below the health route, type:
   ```python
   todos = []


   @app.get("/api/todos")
   def list_todos():
       return todos


   @app.post("/api/todos")
   def add_todo(title: str):
       todo = {"id": len(todos) + 1, "title": title, "done": False}
       todos.append(todo)
       return todo
   ```
   Save. `--reload` restarts the service by itself. Reload `/docs`, add two todos with **Try it out**, then list them.
6. Stop the service with **Ctrl+C** in the terminal, start it again and list the todos: the list is empty. Memory only lasts while the program runs; session 4 fixes that with a database.

All addresses start with `/api`. In session 8 the cloud uses this to tell API requests from web pages.

If time runs short: `scripts/catch-up.sh 01` gives the finished service.

## Planned failure

Open `/api/todo` (without the "s"). The API answers **404 Not Found**, an HTTP **status code**. Compare the address with the list in `/docs` and fix it.

## CV words

REST, API, JSON, HTTP, backend, endpoint, FastAPI, Django, Flask, Spring Boot, Node.js, Express, Python, Java, C#, IDE, terminal, Bash, virtual environment, Swagger. See the [CV words card for session 1](../cards/01-rest-api.md).
