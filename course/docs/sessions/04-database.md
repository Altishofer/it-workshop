# Session 4: A database and a mapper

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 03`, then `cp -r checkpoints/session-04/sql work/`. **Result:** the API stores todos in a database.

## Videos

- [SQL Explained in 100 Seconds](https://www.youtube.com/watch?v=zsjvFFKOm3c) (Fireship).

## Goals

- You write **SQL** (Structured Query Language) yourself: insert, select, update, delete and a join.
- You see a **relational database**: data in tables with rows and columns, linked by ids.
- You see what an **ORM** (object-relational mapper, here SQLAlchemy) does: it writes the SQL for the program.

## Exercise

1. Practice SQL in a fresh practice database:
   ```bash
   cd work
   python -m sqlite3 practice.db
   ```
   Copy the blocks from `sql/exercises.sql` one at a time and watch each result.
2. Together with your facilitator, move the API from the JSON file to the database: `app/db.py` connects, `app/models.py` describes the `todos` table as one Python class (if time runs short: `cp -r checkpoints/session-04/app work/`).
3. Start the API as in session 3. The todos are now in `todos.db`, a **SQLite** database (a database in one file). Restart the API: the todos are still there.
4. Your facilitator explains: in session 7 and in the cloud the same code talks to **PostgreSQL**, a database server, without changing a line.

## Planned failure

Type a query with a mistake, for example `SELEC * FROM tasks;`. The database answers with a **syntax error** and points near the wrong word. Fix it.

## CV words

SQL, PostgreSQL, MySQL, Oracle, SQL Server, SQLite, MongoDB, NoSQL, ORM, Hibernate, SQLAlchemy, Entity Framework. See the [CV words card for session 4](../cards/04-database.md).
