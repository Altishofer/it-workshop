# Session 2: Git and GitHub

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 01`. **Result:** a route that marks a todo as done, merged through a pull request.

## Videos

- [How GitHub works](https://www.youtube.com/watch?v=w3jLJU7DT5E) (GitHub).
- [Git Explained in 100 Seconds](https://www.youtube.com/watch?v=hwP7WQkmECE) (Fireship).

## Goals

- You save versions of your work with **Git** (a version control system) and undo a mistake.
- You work on a **branch** (a separate line of work) and propose it with a **pull request** (a request to merge a change, with a review).
- You understand why teams use **code review**: a second pair of eyes before anything goes live.

## Exercise

Follow the Git exercise sheet `checkpoints/session-02/GIT-EXERCISE.md`:

1. `git status`, `git add`, `git commit`: save a version.
2. Break a line, see it with `git diff`, undo it with `git restore`.
3. Create the branch `add-done-route`, add the route that marks a todo as done, **push** (upload) it to GitHub.
4. Open a pull request, answer your facilitator's review comment, merge.

## Planned failure

While your branch was open, your facilitator changed the same line on `main`. GitHub says **This branch has conflicts**, a **merge conflict**. You decide which line to keep and remove the markers `<<<<<<<`, `=======`, `>>>>>>>`.

## CV words

Git, GitHub, GitLab, Bitbucket, commit, branch, merge, pull request, code review. See the [CV words card for session 2](../cards/02-git.md).
