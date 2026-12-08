# Facilitator guide

Technical background for whoever runs the course: what lives where, the rules, the setup steps in order, and how to check the course still works. The learner does not need this page; her start page is the [README](README.md).

## What is where

| Path | Content |
|---|---|
| `course/docs/` | Course website: session pages, CV words cards, concept cards, map, videos, glossary |
| `course/facilitator/` | Facilitator notes per session (not part of the website, but readable in the public repo) |
| `work/` | The learner's workspace; every exercise happens here |
| `checkpoints/session-01..07/` | Complete reference copies of `work/` at the end of each session |
| `scripts/catch-up.sh NN` | Resets `work/` to the end of session NN (08–10 use 07); saves the old `work/` to `.backups/` |
| `infra/bootstrap/` | Terraform: state bucket, GitHub login to AWS (OIDC), deploy roles, shared image registry, budget alert |
| `infra/modules/todo/` | Terraform for one stage: network, CloudFront + WAF, load balancer, ECS Fargate, RDS PostgreSQL, IAM |
| `infra/envs/{test,prod}/` | The two stages |
| `.github/workflows/` | `ci.yml` tests `work/` on pull requests, `deploy.yml` ships merges to test and prod, `pages.yml` publishes the website |
| `scripts/create-board.sh` | Creates the ten session issues and the progress board |
| `scripts/verify.sh` | Runs all local quality gates (`--all` adds Docker and browser tests) |

## Rules

- Real CVs never enter this repository or the Codespace. They are read on paper or on the facilitator's screen. `.gitignore` blocks `cvs/`, `*.pdf` and `*.docx` as a second line of defense.
- No AWS keys anywhere. The facilitator signs in with `aws sso login`; GitHub Actions uses OpenID Connect roles.
- The repository is public (free GitHub Pages needs it). The app holds only demo data.
- Video links in `course/docs/videos.md` are proposals marked *unverified* until the facilitator has watched and approved them.

## Hand-off: the facilitator's steps, in order

Everything below is done by the facilitator. Steps 1 and 2 are done (repository pushed on 2026-12-08, secret scanning and Pages switched on, website live at https://altishofer.github.io/it-workshop/).

1. ✅ **Create the public repo and push.**
   ```bash
   git init -b main
   git add .
   git status            # check: no CVs, no *.tfstate, no node_modules
   git commit -m "IT workshop course"
   gh repo create OWNER/it-workshop --public --source . --push
   ```
2. ✅ **Enable secret scanning with push protection, and Pages with GitHub Actions as the source.**
   Settings → Code security → Secret Protection: enable, and enable *Push protection*.
   Settings → Pages → Build and deployment → Source: *GitHub Actions*. Then run the *Course website* workflow once (Actions → Course website → Run workflow).
3. **Create the `test` and `prod` environments; prod gets required reviewers and is limited to main.**
   Add the learner as a collaborator with write access, so she can push branches.
   Settings → Environments → New environment `test`. Then `prod`: *Required reviewers* (yourself and the learner, who approves in session 8), *Deployment branches and tags* → *Selected branches* → `main`.
4. **Run `gh auth refresh -s project`, then the board script.**
   ```bash
   gh auth refresh -s project
   scripts/create-board.sh --dry-run   # check what it will create
   scripts/create-board.sh
   ```
   Then open the project and switch its layout to *Board*.
5. **`aws sso login`, then apply bootstrap, set the role-ARN variables, apply both stages and set `DEPLOY_ENABLED` before session 8.**
   ```bash
   aws sso login                       # device code; no keys are stored
   cd infra/bootstrap
   terraform init
   terraform apply -var github_repo=OWNER/it-workshop -var budget_email=you@example.com
   terraform output -raw next_steps    # prints the commands below with real values
   ```
   Keep a copy of `infra/bootstrap/terraform.tfstate` outside the Codespace until session 10; it is the only record of the bootstrap.
   Run the three `gh variable set` lines from `next_steps` (role ARN per environment, registry name). Then, for `test` and then `prod`:
   ```bash
   cd infra/envs/test
   terraform init -backend-config="bucket=<state bucket from next_steps>"
   terraform plan
   terraform apply
   terraform output -raw github_variables | bash   # sets cluster, service, bucket, CDN id
   ```
   Before session 8: commit the session 7 state of `work/` to `main` (`scripts/catch-up.sh 07`), then
   ```bash
   gh variable set DEPLOY_ENABLED --body true
   git commit --allow-empty -m "First deploy" && git push   # or any change under work/
   ```
   The first run ships the first image to test; approve production. Until then the ECS services cannot start, because there is no image yet. Open both addresses (`terraform output url`) and check `/api/health`.
   Running cost from session 8 to 10 is a few dollars per day per stage (NAT gateway, load balancer, database, WAF, containers); the budget alert e-mails you at 50% of the monthly limit.
6. **At session 10, destroy prod, then test, then bootstrap.**
   ```bash
   (cd infra/envs/prod && terraform destroy)
   (cd infra/envs/test && terraform destroy)
   (cd infra/bootstrap && terraform destroy -var github_repo=OWNER/it-workshop -var budget_email=you@example.com)
   gh variable set DEPLOY_ENABLED --body false
   ```
   The bootstrap refuses to go while a stage still has resources (the planned failure of session 10). If a VPC deletion times out, run the destroy again after a few minutes.

## Working on the course

```bash
pip install -r .devcontainer/requirements.txt    # already done in a Codespace
# Outside a Codespace: python3 -m venv .venv && .venv/bin/pip install -r .devcontainer/requirements.txt checkov
#                      export PATH=$PWD/.venv/bin:$PATH
scripts/verify.sh            # tests, website build, Terraform validate, tflint, checkov
scripts/verify.sh --all      # plus Docker Compose and Playwright smoke tests of the three frontends
mkdocs serve -a 0.0.0.0:8001 # preview the website
```

`verify.sh` expects `pytest`, `mkdocs`, `terraform`, `tflint` and `checkov` on the PATH (`pip install checkov` for the last one), and Docker plus Node.js 24 for `--all`. The Codespace has all of them except tflint and checkov.
