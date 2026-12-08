#!/usr/bin/env bash
# Tests scripts/check-stages-destroyed.sh with a fake "aws" command (no AWS access).
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/state"
cat > "$tmp/bin/aws" <<STUB
#!/usr/bin/env bash
# aws s3api head-object --bucket B --key K   |   aws s3 cp s3://B/K -
if [[ "\$1 \$2" == "s3api head-object" ]]; then [[ -f "$tmp/state/\${6%%/*}" ]]; exit; fi
if [[ "\$1 \$2" == "s3 cp" ]]; then key="\${3#s3://*/}"; cat "$tmp/state/\${key%%/*}"; exit; fi
exit 1
STUB
chmod +x "$tmp/bin/aws"
guard() { PATH="$tmp/bin:$PATH" "$root/scripts/check-stages-destroyed.sh" bucket; }
fail() { echo "FAIL: $*" >&2; exit 1; }

echo '{"resources":[{"type":"aws_vpc"}]}' > "$tmp/state/test"
echo '{"resources":[]}' > "$tmp/state/prod"
if out=$(guard 2>&1); then fail "guard allowed destroy while test exists"; fi
[[ "$out" == *"test (1 resources)"* ]] || fail "unclear message: $out"

echo '{"resources":[]}' > "$tmp/state/test"
guard >/dev/null || fail "guard refused although both stages are empty"

rm "$tmp/state/test" "$tmp/state/prod"
guard >/dev/null || fail "guard refused although no stage state exists"
echo "teardown guard: all scenarios pass"
