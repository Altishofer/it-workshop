#!/usr/bin/env bash
# Creates the progress board: one GitHub issue per session, each with a checklist,
# on a GitHub project with the columns Todo, In Progress and Done.
#
#   scripts/create-board.sh --dry-run   print what would be created, create nothing
#   scripts/create-board.sh             create it (needs: gh auth refresh -s project)
#
# Run it once. Issues that already exist (same title) are skipped.
set -euo pipefail

dry_run=false
case "${1:-}" in
  --dry-run) dry_run=true ;;
  "") ;;
  *) echo "Usage: scripts/create-board.sh [--dry-run]" >&2; exit 2 ;;
esac

project_title="IT Workshop progress"
sessions=(
  "01|REST API|01-rest-api"
  "02|Git and GitHub|02-git"
  "03|The API grows up|03-api-grows"
  "04|Database and mapper|04-database"
  "05|Tests and CI|05-tests-ci"
  "06|Three frontends|06-frontends"
  "07|Packages and containers|07-containers"
  "08|Cloud and first rollout|08-cloud"
  "09|Failure drills|09-failure-drills"
  "10|Big picture, real CVs and teardown|10-big-picture"
)

body_for() {
  cat <<BODY
Session page: \`course/docs/sessions/$1.md\` (also on the course website).

- [ ] Videos watched
- [ ] Word list written (every word I did not understand)
- [ ] Exercise done
- [ ] CV words card reviewed
BODY
}

if $dry_run; then
  echo "Dry run: would create the project \"$project_title\" and these ${#sessions[@]} issues:"
  for entry in "${sessions[@]}"; do
    IFS='|' read -r number topic page <<<"$entry"
    echo
    echo "## Session $number: $topic"
    body_for "$page"
  done
  exit 0
fi

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
owner=${repo%%/*}

gh label create session --repo "$repo" --color 5319e7 --description "Workshop session" --force >/dev/null

number=$(gh project list --owner "$owner" --format json --jq ".projects[] | select(.title == \"$project_title\") | .number" | head -1)
if [[ -z "$number" ]]; then
  number=$(gh project create --owner "$owner" --title "$project_title" --format json --jq .number)
  echo "Created project #$number"
fi
gh project link "$number" --owner "$owner" --repo "$repo" >/dev/null 2>&1 || true

# Every new project has a Status field with the options Todo, In Progress and Done.
project_id=$(gh project view "$number" --owner "$owner" --format json --jq .id)
status_field=$(gh project field-list "$number" --owner "$owner" --format json \
  --jq '.fields[] | select(.name == "Status") | .id')
todo_option=$(gh project field-list "$number" --owner "$owner" --format json \
  --jq '.fields[] | select(.name == "Status") | .options[] | select(.name == "Todo") | .id')

for entry in "${sessions[@]}"; do
  IFS='|' read -r session topic page <<<"$entry"
  title="Session $session: $topic"
  url=$(gh issue list --repo "$repo" --state all --search "\"$title\" in:title" --json title,url \
    --jq ".[] | select(.title == \"$title\") | .url" | head -1)
  if [[ -n "$url" ]]; then
    echo "Exists:  $title"
  else
    url=$(gh issue create --repo "$repo" --title "$title" --label session --body "$(body_for "$page")")
    echo "Created: $title"
  fi
  item=$(gh project item-add "$number" --owner "$owner" --url "$url" --format json --jq .id)
  if [[ -n "$status_field" && -n "$todo_option" ]]; then
    gh project item-edit --id "$item" --project-id "$project_id" \
      --field-id "$status_field" --single-select-option-id "$todo_option" >/dev/null
  fi
done

echo
echo "Done. Open the project on GitHub and switch its view to Board (View 1 > Layout > Board)."
