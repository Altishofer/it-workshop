# Git exercise sheet (session 2)

Work in the terminal of your Codespace, inside the repository root. Type every command yourself.

## 1. Look around
```bash
git status          # what changed since the last saved version?
git log --oneline   # the saved versions (commits) so far
```

## 2. Save a version
```bash
git add work/todo.py
git commit -m "Add my todo script"
git log --oneline
```

## 3. Undo a mistake
Delete a line in `work/todo.py` on purpose and save the file. Then:
```bash
git diff                   # shows exactly what you changed
git restore work/todo.py   # back to the last commit
```

## 4. Work on a branch
```bash
git switch -c add-done-command
```
Add the `done` command to `todo.py` (your facilitator shows you how), then:
```bash
git add work/todo.py
git commit -m "Add done command"
git push -u origin add-done-command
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
