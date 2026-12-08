# Session 5: Tests and CI

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 04`, then `cp -r checkpoints/session-05/tests checkpoints/session-05/pytest.ini checkpoints/session-05/requirements.txt work/`. **Result:** `work/tests/test_api.py` and a green pipeline.

## Videos

- [Software Testing Explained in 100 Seconds](https://www.youtube.com/watch?v=u6QfIXgjwGQ) (Fireship).
- [DevOps CI/CD Explained in 100 Seconds](https://www.youtube.com/watch?v=scEDHsr3APg) (Fireship).

## Goals

- You run **automated tests**: small programs that check the app does what it should.
- You see **CI** (continuous integration): GitHub runs the tests on every pull request, before anyone merges.
- You understand why a red test is good news: the mistake is found before a user finds it.

## Exercise

1. Read `work/tests/test_api.py` together. Each test has a name that says what it checks.
2. Run them:
   ```bash
   cd work
   pytest -v
   ```
3. Create a branch, push it and open a pull request. On GitHub, open the **Checks** tab: the **pipeline** (the automatic steps, here GitHub Actions) runs the same tests.
4. The pipeline is defined in `.github/workflows/ci.yml`. Before this session there were no tests in `work/`, so the test step was skipped.

## Planned failure

In `app/main.py`, change the status code for a missing todo from `404` to `400`. Run `pytest` again: exactly one test turns red, `test_delete_missing_todo_returns_404`. Push it: the pipeline turns red too, and the pull request shows a red cross. Change it back: green.

## CV words

unit test, integration test, TDD, pytest, JUnit, CI/CD, pipeline, GitHub Actions, GitLab CI, Jenkins. See the [CV words card for session 5](../cards/05-tests-ci.md).
