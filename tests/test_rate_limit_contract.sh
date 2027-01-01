#!/bin/bash
# Contract: rate limiting is a design section, a review check and a spec-writer step (ADR-0020).
set -e
cd "$(dirname "$0")/.."
TPL=templates/design.md.tpl
REVIEW=skills/design-quality-review/SKILL.md
WRITER=skills/spec-writer/SKILL.md
FLOW=skills/dev-bugfix-workflow/SKILL.md
ADR=docs/adr/0020-rate-limiting-in-design.md

grep -q '^### 2c. Rate limiting' "$TPL" || { echo "✗ design template lacks 2c"; exit 1; }
for word in 'Algorithm' 'Per-caller override' 'Override source' 'Outbound dependency' 'If limiter fails'; do
  grep -q "$word" "$TPL" || { echo "✗ design template lacks: $word"; exit 1; }
done
echo "✓ design template has section 2c"

grep -q '^15\. \*\*Rate limiting\.\*\*' "$REVIEW" || { echo "✗ design-quality-review lacks check 15"; exit 1; }
grep -q 'ADR-0020' "$WRITER" || { echo "✗ spec-writer does not name ADR-0020"; exit 1; }
grep -q 'deployment fit, rate limiting' "$FLOW" || { echo "✗ workflow gate list omits rate limiting"; exit 1; }
for clause in 'names no' 'skips the WAF' 'fixed window' 'polling without a limiter' 'circuit\|breaker' 'poc.md'; do
  sed -n '/^15\. \*\*Rate limiting/,/^## Java/p' "$REVIEW" | tr '\n' ' ' | grep -q "$clause" || { echo "✗ check 15 lacks: $clause"; exit 1; }
done
[ -f "$ADR" ] || { echo "✗ ADR 0020 missing"; exit 1; }
echo "✓ review check, spec-writer step, workflow gate and ADR present"
