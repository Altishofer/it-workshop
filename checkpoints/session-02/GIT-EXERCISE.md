# Git exercise sheet (session 2)

Work in the terminal of your Codespace, inside the repository root. Type every command yourself.

## 1. Look around
```bash
git status          # what changed since the last saved version?
git log --oneline   # the saved versions (commits) so far
```

## 2. Save a version
```bash
git add work/app work/requirements.txt
git commit -m "Add my todo API"
git log --oneline
```

## 3. Undo a mistake
Delete a line in `work/app/main.py` on purpose and save the file. Then:
```bash
git diff                       # shows exactly what you changed
git restore work/app/main.py   # back to the last commit
```

## 4. Work on a branch
```bash
git switch -c add-done-route
```
Add the route that marks a todo as done to `work/app/main.py`, and add it to the `Routes:` line at the top (your facilitator shows you how):
```python
@app.patch("/api/todos/{todo_id}")
def mark_done(todo_id: int):
    for todo in todos:
        if todo["id"] == todo_id:
            todo["done"] = True
            return todo
```
Try it in `/docs`, then:
```bash
git add work/app/main.py
git commit -m "Add done route"
git push -u origin add-done-route
```

## 5. Pull request and code review
Open GitHub, click **Compare & pull request**, write one sentence about the change and ask your facilitator for a review. Answer the review comment, then merge.

## 6. Planned failure: merge conflict
While your branch was open, your facilitator changed the same line on `main`. GitHub says **This branch has conflicts**. Click **Resolve conflicts**, keep the line you want, delete the markers `<<<<<<<`, `=======`, `>>>>>>>`, and mark it as resolved.

## 7. Back to main
```bash
git switch main
git pull
```
