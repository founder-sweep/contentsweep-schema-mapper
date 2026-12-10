#!/usr/bin/env bash
# Reproduce the reviewed mapping with the bundled synthetic fixtures.
set -euo pipefail

python="${SCHEMA_MAPPER_PYTHON:-python3.12}"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
fixtures="$script_dir"
if [[ -d "$script_dir/fixtures" ]]; then
  fixtures="$script_dir/fixtures"
fi
"$python" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else "Python 3.12 or later is required")'
output="$(mktemp -d "$PWD/schema-mapper-demo.XXXXXX")"
wheel="$output/contentsweep_schema_mapper-2.0.0b2-py3-none-any.whl"
"$python" - "$fixtures" "$wheel" <<'PY'
from hashlib import sha256
from pathlib import Path
from sys import argv
from urllib.request import urlopen

fixtures, wheel = map(Path, argv[1:])
checksums = {
    "vendor.csv": "2c0f12f6355cd033f374bebb65c7c4c3666d31dfaa19c4f90a13a99b920d4df6",
    "customer.schema.json": "a8a0cfacc7fb81694e1a8626c42fd236e2c6d969acf1ca94b253826cf90b3ae4",
    "decisions.json": "34d43c3d634e1692fc2b9732ccad1db968d15b94908ce589691aaad910539497",
    "later.csv": "01fca02c0b725b514cda94887544937b42635bea8bda64900bf0a9714307d659",
    "drift.csv": "93ae254d149d30c8ae9b9d1425ee2126893d32dfbb33beaf28378b6c8aa0562a",
}
for filename, checksum in checksums.items():
    if sha256((fixtures / filename).read_bytes()).hexdigest() != checksum:
        raise SystemExit(f"Fixture differs from the reviewed sample: {filename}")
with urlopen("https://schema.contentsweep.ai/runtime/download", timeout=30) as response:
    data = response.read(8_000_000)
if sha256(data).hexdigest() != "ac027620eede5acea16b79843bc1db9c1b8bbd3ee73e64d29d7cb35a23295704":
    raise SystemExit("Schema Mapper wheel checksum failed")
wheel.write_bytes(data)
PY

"$python" -m venv "$output/.venv"
"$output/.venv/bin/python" -m pip --disable-pip-version-check install --quiet --no-index --no-deps "$wheel"
mapper="$output/.venv/bin/schema-map"
scope=(--user synthetic-demo --vendor example-vendor --domain customer-imports)

"$mapper" map "$fixtures/vendor.csv" --target "$fixtures/customer.schema.json" --out "$output/proposal.json" >/dev/null
"$python" - "$fixtures/decisions.json" "$output/decisions.json" <<'PY'
import json
from pathlib import Path
from sys import argv

source, output = map(Path, argv[1:])
decisions = json.loads(source.read_text())
decisions["credit_limit"] = "credit_limit"  # Reviewed same-name decimal in the synthetic file.
output.write_text(json.dumps(decisions, indent=2) + "\n")
PY
"$mapper" resolve "$output/proposal.json" --decisions "$output/decisions.json" --out "$output/reviewed.json" >/dev/null
"$mapper" review "$output/reviewed.json" > "$output/review.json"
fingerprint="$("$python" -c 'import json,sys; print(json.load(open(sys.argv[1]))["mapping_fingerprint"])' "$output/reviewed.json")"
"$mapper" approve "$output/reviewed.json" --expect "$fingerprint" --reviewer "ContentSweep synthetic fixture" \
  "${scope[@]}" --out "$output/handoff.json" >/dev/null
"$mapper" generate "$output/handoff.json" --out "$output/transform.py" >/dev/null
for delivery in vendor later; do
  "$mapper" transform "$output/handoff.json" "$fixtures/$delivery.csv" "${scope[@]}" \
    --out "$output/$delivery.jsonl" --receipt "$output/$delivery-receipt.json" >/dev/null
done
status=0
"$mapper" drift "$output/handoff.json" "$fixtures/drift.csv" "${scope[@]}" > "$output/drift.json" || status=$?
if [[ "$status" -ne 2 ]]; then
  printf 'Expected a review stop on the changed header. See %s/drift.json\n' "$output" >&2
  exit 1
fi

"$python" - "$output" <<'PY'
import json
from decimal import Decimal
from pathlib import Path
from sys import argv

output = Path(argv[1])
for delivery in ("vendor", "later"):
    row = json.loads((output / f"{delivery}.jsonl").read_text().splitlines()[0], parse_float=Decimal)
    if row.get("customer_id") != "000401" or row.get("credit_limit") != Decimal("123456789012.123456789"):
        raise SystemExit(f"Exact-value verification failed: {delivery}")
drift = json.loads((output / "drift.json").read_text())
if drift.get("compatible") is not False or drift.get("status") != "review_required":
    raise SystemExit("Changed input did not stop for review")
PY
printf 'Approved mapping, reusable transform, two receipts, and drift decision in %s\n' "$output"
