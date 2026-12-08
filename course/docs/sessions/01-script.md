# Session 1: A script

**Time:** 1 hour. **Start:** an empty `work/` folder. **Result:** `work/todo.py`.

## Videos

- [Python in 100 Seconds](https://www.youtube.com/watch?v=x7X9w_GIm1s) (Fireship, about 2 minutes). See [Videos](../videos.md).

## Goals

- You write a program and run it in the **terminal** (the text window where you type commands).
- You see that a program forgets everything when it stops, unless it saves to a **file**.
- You know what an **IDE** (integrated development environment, a code editor with helpers) does for a developer.

## Exercise

1. Open your Codespace. Create the file `work/todo.py`.
2. Together with your facilitator, write two commands: `add` puts a todo on the list, `list` shows the list.
3. Save the list in `todos.json`, a text file in **JSON** (JavaScript Object Notation, a common format for data).
4. Run it:
   ```bash
   cd work
   python todo.py add "Read CV of the Java developer"
   python todo.py list
   ```
5. Open `todos.json` and look at what your program wrote.

## Planned failure

Your facilitator asks you to change one word in `todo.py`. It contains a typo, and the program crashes with a red **traceback** (Python's error report). Read it from the bottom: the last line says *what* went wrong, the line above says *where*. Fix the typo and run it again.

## CV words

Python, Java, C#, script, terminal, IDE, VS Code. See the [CV words card for session 1](../cards/01-script.md).
