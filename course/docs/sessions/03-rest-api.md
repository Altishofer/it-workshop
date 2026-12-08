# Session 3: A REST API

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 02`. **Result:** `work/app/main.py`, a web service.

## Videos

- [What is an API? (in 3 minutes)](https://www.youtube.com/watch?v=s7wmiS2mSXY) (MuleSoft).
- [What is a REST API?](https://www.youtube.com/watch?v=lsMQRaeKNDk) (IBM Technology).

## Goals

- The todo list becomes a **backend** service with an **API** (application programming interface: a fixed way for programs to talk to each other).
- You know the **REST** style: addresses (URLs) name things, **HTTP** methods say what to do (GET read, POST add, PATCH change, DELETE remove).
- You can read an HTTP **status code**: 200 OK, 201 created, 404 not found, 422 invalid input.

## Exercise

1. Write `work/app/main.py` together with your facilitator (if time runs short, copy it: `cp -r checkpoints/session-03/app checkpoints/session-03/requirements.txt work/`). It uses **FastAPI**, a Python **framework** (a toolkit that does the routine work).
2. Start the service:
   ```bash
   cd work
   uvicorn app.main:app --reload
   ```
3. Open port 8000 in the browser (Codespaces shows a link) and add `/docs` to the address. FastAPI shows every route of the API.
4. Add two todos, list them, mark one as done, delete one. Watch the status codes.
5. Open `/api/todos` directly: this is the **JSON** the frontend will read in session 6.

All addresses start with `/api`. In session 8 the cloud uses this to tell API requests from web pages.

## Planned failure

Open `/api/todo` (without the "s"). The API answers **404 Not Found**. Compare the address with the list in `/docs` and fix it.

## CV words

REST, API, JSON, HTTP, backend, endpoint, FastAPI, Django, Flask, Spring Boot, Node.js, Express. See the [CV words card for session 3](../cards/03-rest-api.md).
