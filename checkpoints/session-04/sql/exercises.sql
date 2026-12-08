-- SQL exercises (session 4). Run them one block at a time.
-- Open a fresh practice database with:   python -m sqlite3 practice.db
-- These tables are only for practice; the app makes its own "todos" table.

-- 1. Create two tables: people, and the tasks that belong to them
CREATE TABLE people (
  id   INTEGER PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

CREATE TABLE tasks (
  id        INTEGER PRIMARY KEY,
  title     VARCHAR(200) NOT NULL,
  done      BOOLEAN NOT NULL DEFAULT FALSE,
  person_id INTEGER REFERENCES people(id)
);

-- 2. INSERT: add rows
INSERT INTO people (id, name) VALUES (1, 'Tatjana'), (2, 'Marco');
INSERT INTO tasks (id, title, done, person_id) VALUES
  (1, 'Read CV of the Java developer', FALSE, 1),
  (2, 'Book interview room',          FALSE, 2),
  (3, 'Send offer letter',            TRUE,  1);

-- 3. SELECT: read rows
SELECT * FROM tasks;
SELECT title FROM tasks WHERE done = FALSE;

-- 4. UPDATE: change a row
UPDATE tasks SET done = TRUE WHERE id = 2;

-- 5. DELETE: remove a row
DELETE FROM tasks WHERE id = 3;

-- 6. JOIN: combine two tables (who does what?)
SELECT people.name, tasks.title, tasks.done
FROM tasks
JOIN people ON people.id = tasks.person_id
ORDER BY people.name;
