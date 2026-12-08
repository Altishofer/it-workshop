---
title: IT Workshop for HR - Plan
type: feat
date: 2026-12-08
origin: workshop-brainstorm.md
artifact_contract: ce-unified-plan/v1
artifact_readiness: implementation-ready
product_contract_source: ce-plan-bootstrap
execution: code
---

# IT Workshop for HR - Plan

## Goal Capsule

- **Objective:** a course repository that teaches an HR colleague with no IT background how software is built, run and deployed, so she can read and judge CVs.
- **Authority:** this plan, then `workshop-brainstorm.md`. Product scope changes go back to the facilitator.
- **Stop conditions:** never push, create GitHub repos, call AWS or publish anything. Prepare it, verify locally and hand the command to the facilitator.

## Product Contract

### Summary
Ten hands-on sessions of about 1 hour (session 6: 1.5 hours) plus a 1-hour Python video pre-course. The origin planned 8 sessions; splitting the cloud part made 10. One todo app grows from a script to a production-style AWS deployment. The course is published as a website with a progress board. Language: English.

### Requirements
**Course flow**
- R1. Sessions: 1 script, 2 Git/GitHub, 3 REST API, 4 SQL + database mapper, 5 tests + CI, 6 three frontends, 7 packages + Docker, 8 cloud architecture tour + first rollout, 9 failure drills, 10 big picture, real CVs, teardown.
- R2. Each session has a pre-session video list (max 15 min), goals, exercise, one planned failure, CV words card and facilitator notes.
- R3. A checkpoint per session lets her restart any session from a clean copy.
- R4. Concept cards without hands-on: login (authentication vs authorization, SSO, OAuth), architecture styles (monolith, microservices, queues, CDN, scaling), security (OWASP, penetration test), Kubernetes; plus a "beyond the course" glossary (AI/ML/LLM, data, mobile, Linux, agile roles).
- R5. A one-page map of the whole system and an architecture diagram.

**Environment and delivery**
- R6. Everything runs in GitHub Codespaces; nothing is installed on her laptop.
- R7. Every merge is tested, then shipped to the test stage, then to production after approval; a red pipeline ships nothing.
- R8. AWS architecture: HTTPS, WAF, load balancer, public/private network, firewall rules, least-privilege IAM, secrets store, logs, health check, database backups.
- R9. Failure drills: missing IAM permission turns the deploy red; WAF blocks a fake attack; the site survives a stopped app copy.
- R10. Teardown at the end of session 10 removes both stages and the bootstrap resources; no AWS resource remains.

**Course website and tracking**
- R11. Course pages are published with GitHub Pages by a pipeline.
- R12. One GitHub issue per session with a checklist, on a To do / In progress / Done board.

### Scope Boundaries
- No Kubernetes cluster, no permanent hosting, no app login.
- Real CVs never enter the repo or the Codespace; they are read on paper or on the facilitator's screen.
- Video links are proposed by the implementer and approved by the facilitator after watching.

## Planning Contract

### Key Technical Decisions
- **App stack:** Python, FastAPI and SQLAlchemy, with SQLite locally and Postgres in containers and AWS. All routes live under `/api` from session 3 on, matching the CloudFront routing.
- **Checkpoints:** `checkpoints/session-01..07/` are complete reference copies, and `work/` is where she works. `scripts/catch-up.sh NN` resets `work/`; sessions 08–10 reuse checkpoint 07, because from then on only `infra/` changes, and `infra/` lives at the root.
- **Frontends:** plain JS, React and Angular call relative `/api` paths through a dev-server proxy, because Codespaces' private ports block cross-port calls. React is the deployed one, the most common in CVs.
- **AWS shape:** region eu-central-1, with the WAF in us-east-1 through an aliased provider. CloudFront serves a private bucket through origin access control and reaches an internal ALB through a CloudFront VPC origin. Without an owned domain, that hop is HTTP inside AWS; the session 8 card names this as a playground limit (production: own domain and certificate). ECS Fargate and RDS sit in private subnets, with one NAT gateway per stage.
- **Who changes what:** the facilitator applies infrastructure. The pipeline only ships the image to the shared ECR, rolls the ECS service, syncs the React build to S3 and invalidates CloudFront.
- **IAM:** one deploy role per stage, trusted only for `repo:OWNER/REPO:environment:test|prod` with `aud` pinned; deploy jobs run only on push to main. The app task reads only its own database secret.
- **Secrets:** RDS manages the master password in Secrets Manager, so it never enters Terraform state. The state bucket blocks public access and is encrypted, versioned and limited to the facilitator and the deploy roles.
- **Workflow gating:** CI runs only when `work/tests/` exists; deploy runs only when the repository variable `DEPLOY_ENABLED` is `true`. This keeps sessions 2–4 free of red runs.
- **Course site:** MkDocs Material, published by its own `pages.yml` rather than the app's deploy pipeline, as the origin had it, so course edits never wait for AWS.

### High-Level Technical Design
```mermaid
flowchart LR
  U[Browser] -->|HTTPS| CF[CloudFront + WAF]
  CF -->|OAC| S3[(Private frontend bucket)]
  CF -->|/api/* via VPC origin| ALB[Internal load balancer]
  subgraph VPC private subnets
    ALB --> ECS[ECS Fargate: API x2]
    ECS --> RDS[(Postgres)]
  end
  ECS --> SM[Secrets Manager]
  GH[GitHub Actions] -->|OIDC role per stage| ECR[Shared ECR] --> ECS
```

### Assumptions
- The playground is an AWS account where the facilitator signs in with `aws sso login` (device code). No AWS keys are stored in Codespaces secrets or files.
- The repo is public, because free GitHub Pages needs it, so facilitator notes are readable too. The app holds only demo data. A budget alert guards the cost, a few dollars per day while it runs from session 8 to session 10.

## Implementation Units

### U1. Repo skeleton and Codespace
**Goal:** the repo opens in a Codespace with Python, Node, Docker, Terraform and AWS CLI ready. **Requirements:** R3, R6. **Dependencies:** none.
**Files:** `.devcontainer/devcontainer.json`, `scripts/catch-up.sh`, `work/README.md`, `README.md`, `.gitignore` (ignores `cvs/`, `*.pdf`, `*.docx`, `*.tfstate`).
**Test scenarios:** `catch-up.sh 03` makes `work/` equal to checkpoint 03; `09` restores checkpoint 07; `11` fails with a clear message.

### U2. Sessions 1–4 app checkpoints
**Goal:** checkpoints for the script, Git, API and database sessions. **Requirements:** R1, R3. **Dependencies:** U1.
**Files:** `checkpoints/session-01/todo.py`, `checkpoints/session-02/` (+ Git exercise sheet), `checkpoints/session-03/app/main.py`, `checkpoints/session-04/app/{main,models,db}.py`, `checkpoints/session-04/sql/exercises.sql`.
**Approach:** session 1 saves todos to a JSON file. Session 3 exposes add, list, done, delete and `/api/health`. Session 4 swaps the file for SQLAlchemy and creates the schema at startup under a Postgres advisory lock (no lock needed on SQLite). `exercises.sql` covers insert, select, update, delete and one join.
**Test scenarios:** add then list returns the todo; done changes status; deleting a missing id returns 404; an empty title returns 422; the SQL exercises run on a fresh database.

### U3. Session 5 tests and CI
**Goal:** pytest suite and a gated CI pipeline on `work/`. **Requirements:** R1, R7. **Dependencies:** U2.
**Files:** `checkpoints/session-05/tests/test_api.py`, `.github/workflows/ci.yml`, `course/docs/sessions/05-*.md`.
**Test scenarios:** green on checkpoint 5; changing the 404 handling fails exactly one named test; with checkpoint 2 in `work/`, CI is skipped, not red.

### U4. Session 6 three frontends
**Goal:** the same todo screen in plain JS, React and Angular. **Requirements:** R1. **Dependencies:** U2.
**Files:** `checkpoints/session-06/frontend-{plain,react,angular}/` with proxy configs, `course/docs/sessions/06-*.md`.
**Test scenarios:** one Playwright smoke test per frontend adds, completes and deletes a todo through the proxy; the React build succeeds.

### U5. Session 7 packages and containers
**Goal:** a Dockerfile for the API and a compose file with Postgres. **Requirements:** R1. **Dependencies:** U2, U4.
**Files:** `checkpoints/session-07/{Dockerfile,compose.yaml,requirements.txt}`.
**Test scenarios:** `docker compose up` answers `/api/health` with 200; data survives a restart; starting two API containers at once creates the schema once without errors.

### U6. AWS infrastructure
**Goal:** Terraform for bootstrap and two stages. **Requirements:** R8, R10. **Dependencies:** U5.
**Files:** `infra/bootstrap/` (state bucket, OIDC provider, deploy roles, shared ECR, budget alert), `infra/modules/todo/{network,edge,app,db,iam}.tf`, `infra/envs/{test,prod}/main.tf`.
**Approach:** the WAF web ACL has the AWS managed Common and SQLi rule sets plus a rate-based rule, all blocking. The `/api/*` behavior allows all methods, uses CachingDisabled and forwards all viewer headers except Host. The ALB security group admits only the VPC-origin security group. RDS is encrypted, with automated backups. For a clean destroy: no RDS final snapshot or deletion protection, buckets and ECR force-delete, and a secret recovery window of 0.
**Test scenarios:** `terraform init -backend=false` plus `validate` for bootstrap and both stages; checkov or tflint finds no public bucket or database, no wildcard IAM action and no wildcard OIDC `sub`.
**Verification:** the facilitator's `plan`, then `apply`, serves the app over HTTPS, and a direct request to the ALB is impossible.

### U7. Deploy pipeline and drills
**Goal:** merge → test → ship to test → approval → ship to prod. **Requirements:** R7, R9. **Dependencies:** U3, U6.
**Files:** `.github/workflows/deploy.yml`, `course/docs/sessions/09-*.md`.
**Approach:** drills: remove one action from the test deploy role; request `/api/todos?q=' OR 1=1--`; stop one ECS task.
**Test scenarios:** a failing test stops the run before shipping; the prod job waits for approval; with `DEPLOY_ENABLED` unset the job is skipped; the SQLi request returns 403.

### U8. Course content and website
**Goal:** the remaining session pages, cards, maps and notes, published by `pages.yml`. **Requirements:** R1, R2, R4, R5, R11. **Dependencies:** U2–U7 for session pages; cards, glossary and pre-course can start right away.
**Files:** `mkdocs.yml`, `course/docs/{index,pre-course,videos,glossary,map}.md`, `course/docs/sessions/{01..04,07,08,10}-*.md`, `course/docs/cards/` (CV words per session), `course/docs/concepts/` (R4 cards), `course/facilitator/01..10.md`, `.github/workflows/pages.yml`.
**Approach:** every session page has the same sections: videos, goals, exercise, planned failure, CV words. Abbreviations are explained the first time they appear. Planned failures: 1 typo crash, 2 merge conflict, 3 wrong URL gives 404, 4 SQL syntax error, 5 red test, 6 API stopped so the screen shows an error, 7 missing package crashes the container, 8 Terraform plan wants to replace something, 9 drills, 10 destroying bootstrap before the stages fails. The session 8 exercise: she changes the app copies from 2 to 3 and watches the facilitator's plan and apply, then edits the page title and watches the pipeline ship it. Session 10 repeats the CV rule. `videos.md` lists proposed links marked "unverified" until the facilitator approves them.
**Test scenarios:** `mkdocs build --strict` passes; every session page has all five sections.

### U9. Progress board
**Goal:** a script that creates ten session issues and the board. **Requirements:** R12. **Dependencies:** U8.
**Files:** `.github/ISSUE_TEMPLATE/session.md`, `scripts/create-board.sh`.
**Test scenarios:** dry-run mode prints ten issue titles with checklists and creates nothing.

## Verification Contract
- `pytest` green on checkpoints 5–7. Playwright smoke green for all three frontends. Compose answers `/api/health` with 200.
- `terraform validate` and the static scan are clean for bootstrap and both stages. `mkdocs build --strict` passes.
- Facilitator-only: pushing, the board script, every AWS `plan`, `apply` and `destroy`, and approving the videos.

## Definition of Done
- All units verified; sessions 1–10 each have a page, a CV words card and facilitator notes.
- No secrets, credentials or CVs in the repo; no leftover experimental code.
- The `README.md` hand-off gives the facilitator's steps in order:
  1. Create the public repo and push.
  2. Enable secret scanning with push protection, and Pages with GitHub Actions as the source.
  3. Create the `test` and `prod` environments; prod gets required reviewers and is limited to main.
  4. Run `gh auth refresh -s project`, then the board script.
  5. `aws sso login`, then apply bootstrap, set the role-ARN variables, apply both stages and set `DEPLOY_ENABLED` before session 8.
  6. At session 10, destroy prod, then test, then bootstrap.
