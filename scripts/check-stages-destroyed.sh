#!/usr/bin/env bash
# Called by the bootstrap's teardown guard. Fails while test or prod still has resources.
#   scripts/check-stages-destroyed.sh STATE_BUCKET
set -euo pipefail
bucket="$1"
left=()
for stage in prod test; do
  key="$stage/terraform.tfstate"
  if aws s3api head-object --bucket "$bucket" --key "$key" >/dev/null 2>&1; then
    count=$(aws s3 cp "s3://$bucket/$key" - | python3 -c 'import json,sys; print(len(json.load(sys.stdin).get("resources", [])))')
    if (( count > 0 )); then left+=("$stage ($count resources)"); fi
  fi
done
if (( ${#left[@]} > 0 )); then
  echo "Refusing to destroy the bootstrap: these stages still exist: ${left[*]}." >&2
  echo "Destroy prod, then test, then the bootstrap." >&2
  exit 1
fi
echo "Both stages are empty, the bootstrap can go."
