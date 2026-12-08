# Session 7: Packages and containers

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 06`, then `cp checkpoints/session-07/compose.yaml checkpoints/session-07/.dockerignore checkpoints/session-07/requirements*.txt work/`. **Result:** the API and a PostgreSQL database run in containers.

## Videos

- [Containers vs VMs: What's the difference?](https://www.youtube.com/watch?v=cjXI-yxqGTI) (IBM Technology).
- [Docker in 100 Seconds](https://www.youtube.com/watch?v=Gjnup-PuquQ) (Fireship).

## Goals

- You understand **packages**: code other people wrote, installed by a **package manager** (pip for Python, npm for JavaScript).
- You build a **container image** with **Docker**: the app plus everything it needs, packed so it runs the same everywhere.
- You start two containers that work together with **Docker Compose**.

## Exercise

1. Open `work/requirements.txt`: the Python packages the API needs, each with a fixed version. `package.json` is the same list for a frontend.
2. Write the `Dockerfile` together, line by line: it is a recipe for the image (if time runs short: `cp checkpoints/session-07/Dockerfile work/`).
3. Start the API and a PostgreSQL database:
   ```bash
   cd work
   docker compose up --build
   ```
4. Open port 8000 and add `/api/health`, then `/docs`. Add a todo.
5. Stop with Ctrl+C and start again: the todo is still there, because the database keeps its data in a **volume**.
6. Start two copies of the API, like in the cloud: `docker compose --profile two-copies up`. The second copy answers on port 8001, with the same data.

## Planned failure

Remove the line `sqlalchemy==...` from `requirements.txt` and run `docker compose up --build` again. The image builds, but the container crashes with `ModuleNotFoundError: No module named 'sqlalchemy'`. Put the line back.

## CV words

pip, npm, Maven, Gradle, NuGet, package, dependency, Docker, container, image, Dockerfile, Docker Compose, registry. See the [CV words card for session 7](../cards/07-containers.md).
