#!/usr/bin/env bash
# byte-by-byte test suite — runs all checks
# Usage: bash scripts/test.sh
# Exit code: 0 = all pass, 1 = failures found

set -uo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_DIR"

PASS=0
FAIL=0
WARN=0

pass() { echo "  ✅ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL + 1)); }
warn() { echo "  ⚠️  $1"; WARN=$((WARN + 1)); }

echo "🧪 byte-by-byte test suite"
echo "=========================="
echo ""

# --- 1. JSON validity + schema ---
echo "📋 JSON validity:"
for f in content/*.json state.json; do
  if python3 -c "import json; json.load(open('$f'))" 2>/dev/null; then
    pass "$f"
  else
    fail "$f — invalid JSON"
  fi
done

# --- 2. JSON schema checks ---
echo ""
echo "📋 JSON schema:"

# NeetCode 150 — must have 150 entries with required fields
python3 -c "
import json, sys
data = json.load(open('content/neetcode-150.json'))
if len(data) != 150:
    print('  ❌ neetcode-150.json: expected 150, got', len(data)); sys.exit(1)
required = {'title', 'difficulty', 'pattern'}
for i, p in enumerate(data):
    missing = required - set(p.keys())
    if missing:
        print(f'  ❌ neetcode-150.json[{i}]: missing {missing}'); sys.exit(1)
# Check for duplicate titles
slugs = [p['title'] for p in data]
dupes = [s for s in set(slugs) if slugs.count(s) > 1]
if dupes:
    print(f'  ❌ neetcode-150.json: duplicate slugs: {dupes}'); sys.exit(1)
print('  ✅ neetcode-150.json: 150 entries, no dupes, schema OK')
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))

# Other content files — check required fields
python3 -c "
import json, sys
# (path, minimum entries, required fields per item)
checks = [
    ('content/system-design.json', 40, {'title', 'difficulty'}),
    ('content/behavioral.json', 40, {'question', 'category'}),
    ('content/python-craft.json', 50, {'title', 'category'}),
    ('content/frontend.json', 50, {'title', 'category'}),  # archived but still valid
    ('content/ai-topics.json', 30, {'title', 'category'}),
]
ok = True
for path, minimum, required in checks:
    data = json.load(open(path))
    if len(data) < minimum:
        print(f'  ❌ {path}: expected at least {minimum}, got {len(data)}'); ok = False; continue
    for i, item in enumerate(data):
        missing = required - set(item.keys())
        if missing:
            print(f'  ❌ {path}[{i}]: missing {missing}'); ok = False; break
    else:
        print(f'  ✅ {path}: {len(data)} entries (≥{minimum}), schema OK')
if not ok: sys.exit(1)
" 2>&1 && PASS=$((PASS + 4)) || FAIL=$((FAIL + 1))

# state.json schema
python3 -c "
import json, sys
s = json.load(open('state.json'))
required = ['currentDay', 'lastSentDate', 'systemDesignIndex', 'leetcodeIndex',
            'behavioralIndex', 'pythonCraftIndex', 'frontendIndex', 'aiTopicIndex', 'history',
            'lastReviewDay', 'reviewDaysCompleted']
missing = [k for k in required if k not in s]
if missing:
    print(f'  ❌ state.json: missing keys: {missing}'); sys.exit(1)
print('  ✅ state.json: all required keys present')
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))

# difficulty-map.json
if [ -f content/difficulty-map.json ]; then
  python3 -c "
import json, sys
data = json.load(open('content/difficulty-map.json'))
if not isinstance(data, (list, dict)):
    print('  ❌ difficulty-map.json: unexpected type'); sys.exit(1)
print('  ✅ difficulty-map.json: valid')
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))
fi

# review-schedule.json
if [ -f content/review-schedule.json ]; then
  python3 -c "
import json, sys
data = json.load(open('content/review-schedule.json'))
if not isinstance(data, (list, dict)):
    print('  ❌ review-schedule.json: unexpected type'); sys.exit(1)
print('  ✅ review-schedule.json: valid')
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))
fi

# --- 3. Shell syntax ---
echo ""
echo "📋 Shell syntax:"
for f in scripts/*.sh; do
  if bash -n "$f" 2>/dev/null; then
    pass "$f"
  else
    fail "$f — syntax error"
  fi
done

# --- 4. Python syntax ---
echo ""
echo "📋 Python syntax:"
for f in scripts/*.py; do
  if python3 -m py_compile "$f" 2>/dev/null; then
    pass "$f"
  else
    fail "$f — syntax error"
  fi
done

# --- 5. No personal info in tracked files ---
echo ""
echo "📋 Personal info check:"
TRACKED_FILES=$(git ls-files | grep -v 'config\.env$' | grep -v '\.gitignore')
# Load secret values from config.env dynamically — nothing hardcoded. We check
# each value with a fixed-string grep (values contain /, ., spaces).
LEAKS=""
if [ -f "$REPO_DIR/config.env" ]; then
  # NOTE: UNSUBSCRIBE_FORM_URL is intentionally public (linked in the site/email),
  # so it is NOT a secret and is excluded to avoid false positives.
  for _key in TELEGRAM_TARGET EMAIL_TARGET SMTP_USER SMTP_APP_PASSWORD \
              SUBSCRIBERS_CSV_URL UNSUBSCRIBE_CSV_URL; do
    _val=$(grep "^${_key}=" "$REPO_DIR/config.env" 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
    # Skip empty values and obvious placeholders from config.env.example
    case "$_val" in
      ""|YOUR_*|your@*|xxxx*|/path/to/*) continue;;
    esac
    _hit=$(echo "$TRACKED_FILES" | xargs grep -Fil "$_val" 2>/dev/null || true)
    [ -n "$_hit" ] && LEAKS="$LEAKS\n  $_key leaked in: $_hit"
  done
else
  echo "  ⚠️  No config.env found, skipping secret leak check"
fi
if [ -z "$LEAKS" ]; then
  pass "No secrets/personal info in tracked files"
else
  fail "Secret leak detected:$(printf "%b" "$LEAKS")"
fi

# --- 6. Placeholder check in cron prompts ---
echo ""
echo "📋 Cron prompt placeholders:"
for f in cron/*.md; do
  if grep -q '{{BBB_REPO_DIR}}' "$f" 2>/dev/null; then
    pass "$f — has {{placeholders}}"
  else
    fail "$f — missing placeholders (may be hardcoded)"
  fi
done

# --- 6b. setup.sh must not wire DEPRECATED prompts ---
echo ""
echo "📋 setup.sh wiring:"
DEPRECATED_REFS=""
for f in $(grep -rli "DEPRECATED" cron/*.md 2>/dev/null); do
  base=$(basename "$f")
  if grep -q "cron/$base" scripts/setup.sh 2>/dev/null; then
    DEPRECATED_REFS="$DEPRECATED_REFS $base"
  fi
done
if [ -z "$DEPRECATED_REFS" ]; then
  pass "setup.sh does not wire any DEPRECATED cron prompt"
else
  fail "setup.sh wires DEPRECATED prompt(s):$DEPRECATED_REFS"
fi

# --- 7. Executables ---
echo ""
echo "📋 Executable permissions:"
for f in scripts/*.sh scripts/*.py; do
  if [ -x "$f" ]; then
    pass "$f"
  else
    warn "$f — not executable"
  fi
done

# --- 8. Content indices in bounds ---
echo ""
echo "📋 State indices in bounds:"
python3 -c "
import json, sys
s = json.load(open('state.json'))
bounds = {
    'systemDesignIndex': ('content/system-design.json', 60),
    'leetcodeIndex': ('content/neetcode-150.json', 150),
    'behavioralIndex': ('content/behavioral.json', 60),
    'pythonCraftIndex': ('content/python-craft.json', 50),
    'frontendIndex': ('content/frontend.json', 50),
    'aiTopicIndex': ('content/ai-topics.json', 30),
}
ok = True
for key, (path, limit) in bounds.items():
    val = s.get(key, 0)
    if val < 0 or val > limit:
        print(f'  ❌ {key}={val} out of bounds [0, {limit}]'); ok = False
    else:
        print(f'  ✅ {key}={val} within [0, {limit}]')
if not ok: sys.exit(1)
" 2>&1 && PASS=$((PASS + 5)) || FAIL=$((FAIL + 1))

# --- 9. Required files exist ---
echo ""
echo "📋 Required files:"
for f in README.md SPEC.md PLAN.md LICENSE CONTRIBUTING.md config.env.example .gitignore state.json; do
  if [ -f "$f" ]; then
    pass "$f"
  else
    fail "$f — MISSING"
  fi
done

# --- 10. send-email.py dry-run (build HTML, don't send) ---
echo ""
echo "📋 Email build check:"
python3 -c "
import sys, os
sys.path.insert(0, 'scripts')

# Verify the HTML builder works without sending
# Just import and check key functions exist
import importlib.util
spec = importlib.util.spec_from_file_location('send_email', 'scripts/send-email.py')
mod = importlib.util.module_from_spec(spec)

# Check the file has the key components
with open('scripts/send-email.py') as f:
    content = f.read()
    checks = ['MIMEMultipart', 'MIMEText', 'smtp.gmail.com', 'load_config', 'md_to_html']
    for c in checks:
        if c not in content:
            print(f'  ❌ send-email.py missing: {c}'); sys.exit(1)
print('  ✅ send-email.py has all required components')
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))

# --- 11. Integration: generate.sh dry-run ---
echo ""
echo "📋 Integration: generate.sh dry-run:"

# Save real state, use temp copy
ORIG_STATE=$(cat state.json)
TMP_STATE="/tmp/bbb-test-state-$$.json"
cp state.json "$TMP_STATE"

# Reset state to zeros for clean test
python3 -c "
import json
s = {
  'currentDay': 0, 'lastSentDate': None,
  'systemDesignIndex': 0, 'leetcodeIndex': 0,
  'behavioralIndex': 0, 'pythonCraftIndex': 0, 'frontendIndex': 0, 'aiTopicIndex': 0,
  'history': [], 'lastReviewDay': 0, 'reviewDaysCompleted': []
}
json.dump(s, open('state.json', 'w'), indent=2)
"

# Clean up any leftover temp files
rm -f /tmp/bbb-section-{1..5}.txt /tmp/bbb-review.txt

# Create temp config.env if missing (CI environment)
CREATED_TEMP_CONFIG=false
if [ ! -f "$REPO_DIR/config.env" ]; then
  cat > "$REPO_DIR/config.env" << TMPCONF
BBB_REPO_DIR="$REPO_DIR"
OPENCLAW_BIN="openclaw"
TELEGRAM_TARGET="test"
EMAIL_TARGET="test@test.com"
CRON_SCHEDULE="0 8 * * *"
QA_SCHEDULE="15 8 * * *"
TIMEZONE="America/Los_Angeles"
MODEL="sonnet"
SMTP_USER="test@test.com"
SMTP_APP_PASSWORD="test"
TMPCONF
  CREATED_TEMP_CONFIG=true
fi

# Test 11a: Normal day (Day 1) — generate.sh prepares sections, advance-state.sh advances state
if bash scripts/generate.sh > /tmp/bbb-test-output.txt 2>&1; then
  ALL_SECTIONS=true
  for i in 1 2 3 4 5; do
    [ -f "/tmp/bbb-section-$i.txt" ] || ALL_SECTIONS=false
  done
  if $ALL_SECTIONS; then
    pass "generate.sh Day 1 — all 5 section files created"
  else
    fail "generate.sh Day 1 — missing section files"
  fi

  # State should NOT be advanced yet (generate.sh no longer advances)
  PRE_DAY=$(python3 -c "import json; print(json.load(open('state.json'))['currentDay'])")

  # Create dummy archive files so advance-state.sh can verify them (must be >500 bytes).
  # Derive the date from the canonical handoff file generate.sh just wrote, so it
  # matches the TIMEZONE the scripts use (a bare `date` here would use the runner's
  # tz and diverge from the scripts near a tz/midnight boundary — e.g. UTC CI).
  TODAY_TEST=$(python3 -c "import json; print(json.load(open('/tmp/bbb-day-info.json'))['date'])")
  ARCHIVE_BACKED_UP=false
  for section in system-design algorithms soft-skills python-craft ai; do
    TARGET="archive/${TODAY_TEST}-${section}.md"
    if [ -f "$TARGET" ]; then
      cp "$TARGET" "$TARGET.test-backup"
      ARCHIVE_BACKED_UP=true
    fi
    python3 -c "print('# Test content for $section\n' + 'Lorem ipsum dolor sit amet consectetur adipiscing elit sed do eiusmod tempor incididunt. ' * 10)" > "$TARGET"
  done

  # Now advance state
  if bash scripts/advance-state.sh > /tmp/bbb-test-advance.txt 2>&1; then
    NEW_DAY=$(python3 -c "import json; print(json.load(open('state.json'))['currentDay'])")
    if [ "$NEW_DAY" = "1" ]; then
      pass "generate.sh Day 1 — state.json advanced to day 1"
    else
      fail "generate.sh Day 1 — expected day 1, got $NEW_DAY"
    fi

    HIST_LEN=$(python3 -c "import json; print(len(json.load(open('state.json'))['history']))")
    if [ "$HIST_LEN" = "1" ]; then
      pass "generate.sh Day 1 — history has 1 entry"
    else
      fail "generate.sh Day 1 — expected 1 history entry, got $HIST_LEN"
    fi
  else
    fail "advance-state.sh Day 1 — script failed"
  fi

  # Restore backed up archive files
  for section in system-design algorithms soft-skills python-craft ai; do
    TARGET="archive/${TODAY_TEST}-${section}.md"
    if [ -f "$TARGET.test-backup" ]; then
      mv "$TARGET.test-backup" "$TARGET"
    else
      rm -f "$TARGET"
    fi
  done
else
  fail "generate.sh Day 1 — script crashed"
fi

# Test 11b: Review day (Day 5)
python3 -c "
import json
s = json.load(open('state.json'))
s['currentDay'] = 4
s['lastSentDate'] = '1970-01-01'  # Reset so generate.sh doesn't skip
s['systemDesignIndex'] = 4
s['leetcodeIndex'] = 4
s['behavioralIndex'] = 4
s['pythonCraftIndex'] = 4
s['frontendIndex'] = 4
s['aiTopicIndex'] = 2
s['history'] = [
  {'day': i, 'date': '2026-01-0{}'.format(i), 'sections': {
    'system_design': {'title': 'test'}, 'algorithms': {'title': 'test'},
    'soft_skills': {'question': 'test'}, 'python_craft': {'title': 'test'},
    'ai': {'title': 'test'}
  }} for i in range(1, 5)
]
json.dump(s, open('state.json', 'w'), indent=2)
"

rm -f /tmp/bbb-section-{1..5}.txt /tmp/bbb-review.txt

if bash scripts/generate.sh > /tmp/bbb-test-output.txt 2>&1; then
  if [ -f "/tmp/bbb-review.txt" ]; then
    pass "generate.sh Day 5 — review file created"
    # Verify review file has content
    if grep -q "REVIEW_DAY: 5" /tmp/bbb-review.txt; then
      pass "generate.sh Day 5 — review file has correct day number"
    else
      fail "generate.sh Day 5 — review file missing day number"
    fi
  else
    fail "generate.sh Day 5 — no review file (expected review day)"
  fi
else
  fail "generate.sh Day 5 — script crashed"
fi

# Restore original state and clean up
echo "$ORIG_STATE" > state.json
rm -f /tmp/bbb-section-{1..5}.txt /tmp/bbb-review.txt /tmp/bbb-test-output.txt "$TMP_STATE"
if $CREATED_TEMP_CONFIG; then rm -f "$REPO_DIR/config.env"; fi

# --- 12. Integration: send-email.py dry-run ---
echo ""
echo "📋 Integration: send-email.py build check:"

python3 -c "
import sys, os, json, io
os.chdir('$REPO_DIR')

# Import the module's functions WITHOUT running main(): exec in a namespace
# whose __name__ is not '__main__', so the entry guard stays dormant regardless
# of quote style. __file__ is set so load_config() (if referenced) resolves.
_ns = {'__name__': 'se_test', '__file__': 'scripts/send-email.py'}
exec(open('scripts/send-email.py').read(), _ns)
globals().update({k: v for k, v in _ns.items() if not k.startswith('__')})

# Test md_to_html with realistic content
test_md = '''# Test Header

Some **bold** and *italic* text.

\`\`\`python
def hello():
    return 'world'
\`\`\`

| Col1 | Col2 |
|------|------|
| a    | b    |

- bullet 1
- bullet 2

> blockquote
'''

# Strip the leading debug comment so we match real emitted tags, not the
# comment's tag names. Use opening-tag prefixes since tags carry inline styles.
html = md_to_html(test_md).split('-->', 1)[-1]
checks = {
    '<h2': 'header conversion',
    '<strong>': 'bold conversion',
    '<em>': 'italic conversion',
    '<pre': 'code block',
    '<table': 'table conversion',
    '<li': 'list items',
    '<blockquote': 'blockquote',
}
ok = True
for tag, desc in checks.items():
    if tag not in html:
        print(f'  ❌ md_to_html missing {desc} ({tag})')
        ok = False

if ok:
    print('  ✅ md_to_html converts all markdown elements correctly')
else:
    sys.exit(1)
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))

# --- 13. Integration: commit.sh README regex ---
echo ""
echo "📋 Integration: commit.sh README regex:"

python3 -c "
import re, sys

readme = open('README.md').read()

# Same regex as commit.sh
match = re.search(r'(<!-- AUTO-UPDATED.*?-->\n\n)\|.*?\n\n', readme, re.DOTALL)
if match:
    # Verify we can replace it
    new_table = '| Field | Value |\n|-------|-------|\n| **Current Day** | Day 99 |'
    result = re.sub(
        r'(<!-- AUTO-UPDATED.*?-->\n\n)\|.*?\n\n',
        r'\1' + new_table + '\n\n',
        readme, flags=re.DOTALL
    )
    if 'Day 99' in result:
        print('  ✅ commit.sh regex matches and replaces correctly')
    else:
        print('  ❌ commit.sh regex replacement failed')
        sys.exit(1)
else:
    print('  ❌ commit.sh regex does not match README')
    sys.exit(1)
" 2>&1 && PASS=$((PASS + 1)) || FAIL=$((FAIL + 1))

# --- 14. Integration: check-exhaustion.sh ---
echo ""
echo "📋 Integration: check-exhaustion.sh:"

# Needs config.env — create temp if missing
CREATED_EXHAUST_CONFIG=false
if [ ! -f "$REPO_DIR/config.env" ]; then
  echo "BBB_REPO_DIR=\"$REPO_DIR\"" > "$REPO_DIR/config.env"
  CREATED_EXHAUST_CONFIG=true
fi

if bash scripts/check-exhaustion.sh > /tmp/bbb-exhaustion-test.txt 2>&1; then
  pass "check-exhaustion.sh — ran clean (no warnings)"
else
  if grep -q "⚠️" /tmp/bbb-exhaustion-test.txt; then
    warn "check-exhaustion.sh — has warnings (may be expected)"
  else
    fail "check-exhaustion.sh — script error"
  fi
fi
rm -f /tmp/bbb-exhaustion-test.txt
if $CREATED_EXHAUST_CONFIG; then rm -f "$REPO_DIR/config.env"; fi

# --- 15. URL validation (optional — network may be unavailable) ---
echo ""
echo "📋 URL validation (optional):"
if timeout 30 python3 scripts/validate-urls.py > /tmp/bbb-url-check.txt 2>&1; then
  pass "All archive URLs reachable"
elif [ $? -eq 124 ]; then
  warn "URL check timed out after 30s — skipped"
else
  BROKEN_COUNT=$(grep -c '❌' /tmp/bbb-url-check.txt 2>/dev/null || echo "?")
  warn "URL check found broken/unreachable links (broken=$BROKEN_COUNT) — network may be unavailable"
fi
rm -f /tmp/bbb-url-check.txt

# --- 16. Archive HTML and RSS regressions ---
echo ""
echo "📋 Archive HTML and RSS generators:"
if python3 scripts/test-archive-generators.py; then
  pass "Archive Python/Frontend rendering and RSS XML"
else
  fail "Archive generator regression"
fi

# --- Summary ---
echo ""
echo "=========================="
TOTAL=$((PASS + FAIL + WARN))
echo "🧪 Results: $PASS passed, $FAIL failed, $WARN warnings ($TOTAL total)"

if [ "$FAIL" -gt 0 ]; then
  echo "💥 TESTS FAILED"
  exit 1
else
  echo "✅ ALL TESTS PASSED"
  exit 0
fi
