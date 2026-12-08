#!/usr/bin/env bash
# Runs the course's local quality gates. Nothing here talks to AWS or pushes anything.
#   scripts/verify.sh           fast gates (tests, docs, Terraform, static scan)
#   scripts/verify.sh --all     plus Docker Compose and the Playwright smoke tests
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
all=false; [[ "${1:-}" == "--all" ]] && all=true
step() { printf '\n=== %s\n' "$*"; }

step "catch-up script"
tests/test_catch_up.sh

step "pytest on checkpoints 05-07"
for s in 05 06 07; do (cd "checkpoints/session-$s" && pytest -q -p no:cacheprovider); done

step "planned failure 5: changing the 404 handling fails exactly one named test"
mutant=$(mktemp -d)
cp -r checkpoints/session-05/. "$mutant/"
sed -i 's/status_code=404/status_code=400/' "$mutant/app/main.py"
result=$(cd "$mutant" && pytest -q -p no:cacheprovider 2>&1 || true)
rm -rf "$mutant"
echo "$result" | grep -q '^FAILED tests/test_api.py::test_delete_missing_todo_returns_404' \
  && echo "$result" | grep -q '1 failed, 7 passed' && echo "ok: only test_delete_missing_todo_returns_404 fails" \
  || { echo "$result"; exit 1; }

step "course content"
python3 tests/test_course.py
NO_MKDOCS_2_WARNING=1 mkdocs build --strict --quiet --site-dir "$(mktemp -d)" && echo "mkdocs strict build ok"

step "teardown guard"
tests/test_teardown_guard.sh

step "board script (dry run)"
[[ $(scripts/create-board.sh --dry-run | grep -c '^## Session') -eq 10 ]] && echo "10 session issues"

step "no CVs, state files or keys in the repository"
found=$(find . \( -path ./node_modules -o -path ./.venv \) -prune -o \( -name '*.pdf' -o -name '*.docx' -o -name '*.tfstate' -o -path '*/cvs/*' \) -print \
  | grep -v node_modules || true)
[[ -z "$found" ]] || { echo "Found: $found"; exit 1; }
if grep -rIEn --exclude-dir={node_modules,.terraform,.git,dist,.angular,.venv} '(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----)' .; then
  echo "Possible credential found"; exit 1
fi
echo "clean"

step "Terraform"
terraform fmt -recursive -check infra
for d in infra/bootstrap infra/envs/test infra/envs/prod; do
  (cd "$d" && terraform init -backend=false -input=false >/dev/null && terraform validate -no-color)
done
(cd infra && tflint --init --config "$PWD/.tflint.hcl" >/dev/null && tflint --recursive --config "$PWD/.tflint.hcl" && echo "tflint clean")
checkov -d infra --config-file infra/.checkov.yaml

if $all; then
  step "Docker Compose (session 07)"
  (
    cd checkpoints/session-07
    export COMPOSE_PROJECT_NAME=courseverify
    trap 'docker compose --profile two-copies down -v >/dev/null 2>&1' EXIT
    docker compose --profile two-copies up -d --build --wait >/dev/null 2>&1
    for port in 8000 8001; do
      code=$(curl -s -o /dev/null -w '%{http_code}' "localhost:$port/api/health")
      [[ $code == 200 ]] || { echo "port $port answered $code"; exit 1; }
    done
    if docker compose --profile two-copies logs api api-copy 2>&1 | grep -qiE 'error|traceback'; then
      echo "errors in API logs after starting two copies at once"; exit 1
    fi
    curl -sf -X POST localhost:8000/api/todos -H 'Content-Type: application/json' -d '{"title":"survives restart"}' >/dev/null
    docker compose --profile two-copies down >/dev/null 2>&1
    docker compose up -d --wait >/dev/null 2>&1
    curl -sf localhost:8000/api/todos | grep -q "survives restart" || { echo "data lost after restart"; exit 1; }
    echo "health 200 on both copies, data survives a restart, no schema errors"
  )

  step "Playwright smoke tests (session 06 frontends)"
  for f in plain react angular; do (cd "checkpoints/session-06/frontend-$f" && npm ci --no-audit --no-fund --loglevel=error); done
  (cd checkpoints/session-06/frontend-react && npm run build >/dev/null && echo "React build ok")
  (cd tests/e2e && npm ci --no-audit --no-fund --loglevel=error && npx playwright install chromium >/dev/null && npx playwright test)
fi

printf '\nAll gates passed.\n'
