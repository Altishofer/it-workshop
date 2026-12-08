# Session 3: The API grows up

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 02`. **Result:** `work/app/main.py` with classes, error handling, logging and one protected route.

## Videos

- [Authentication vs Authorization](https://roadmap.sh/videos/authentication-vs-authorization-explained) (roadmap.sh, short). See [Videos](../videos.md).

## Goals

- You describe data with a **class** (a blueprint for objects): FastAPI checks every input against it, this is **validation**.
- You can read more HTTP **status codes**: 201 created, 204 done without content, 401 not allowed, 404 not found, 422 invalid input.
- You write a **log** (the record a program keeps of what it did), the first place anyone looks when something goes wrong.
- You know the difference between **authentication** (who are you?) and **authorization** (what may you do?), and protect one route with an **API key** (a secret password for programs).
- You read **Swagger** (`/docs`) as the API's manual: schemas, status codes and a lock for protected routes.

## Exercise

Together with your facilitator, change `work/app/main.py` step by step. Keep `uvicorn app.main:app --reload` running and look at `/docs` after each step. If time runs short: `scripts/catch-up.sh 03`.

1. **Classes.** Replace the plain dictionaries with three classes: `NewTodo` (what a caller sends: a title of 1 to 200 characters), `TodoUpdate` (done or not) and `Todo` (what the API answers). In `/docs` the classes appear at the bottom under *Schemas*. Try to add a todo with an empty title: **422**.
2. **Errors.** A small function `find` looks up a todo and answers **404** when it does not exist. Add a route that deletes one todo; it answers **204**.
3. **Logging.** Add `log.info(...)` lines when a todo is added, changed or deleted. Watch them appear in the terminal, next to the request lines of uvicorn. The log holds numbers (ids), not the titles: logs are read by many people, so personal data stays out.
4. **Authorization.** Add one route that deletes *all* todos. Only someone with the admin key may call it. The key is never written in the code: it comes from an **environment variable** (a setting the program reads when it starts). Stop the service and start it with the key:
   ```bash
   ADMIN_KEY=demo uvicorn app.main:app --reload
   ```
   In `/docs` the route now has a lock, and an **Authorize** button appears at the top.

## Planned failure

In `/docs`, call **DELETE /api/todos** (delete all) without authorizing. The API answers **401 Unauthorized**, and the terminal shows a `WARNING` log line. Click **Authorize**, enter `demo`, and call it again: **204**, the list is empty.

## CV words

class, object, validation, Pydantic, logging, authentication, authorization, API key, OpenAPI, Swagger, environment variable. See the [CV words card for session 3](../cards/03-api-grows.md).
