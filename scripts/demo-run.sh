# Records the example run shown on mergewarden.de.
# Usage: scripts/demo-run.sh <directory with the mergewarden binary> > site-demo.txt
# Everything happens in a fresh temporary directory with its own HOME.
BIN=$(cd "$1" && pwd) || exit 1
D=$(mktemp -d)
mkdir -p $D/home $D/shop
cat_(){ /bin/cat "$@"; }; g(){ /usr/bin/git "$@"; }
export HOME=$D/home PATH=$BIN:/usr/bin:/bin
unset GITHUB_TOKEN GITLAB_TOKEN MERGEWARDEN_GITHUB_TOKEN MERGEWARDEN_GITLAB_TOKEN MERGEWARDEN_ROLE MERGEWARDEN_PROJECT MERGEWARDEN_STATE_FILE MERGEWARDEN_RUN MERGEWARDEN_RULES_DIR
g config --global user.name "Demo User"; g config --global user.email demo@example.com
g init -q --bare $D/origin.git; cd $D/shop; g init -q -b main
printf 'def total(prices):\n    return sum(prices)\n' > cart.py
printf 'import unittest\nfrom cart import total\n\nclass CartTest(unittest.TestCase):\n    def test_sum(self):\n        self.assertEqual(total([60, 60]), 120)\n' > test_cart.py
mkdir -p .clara/tickets; echo '{ "version": 1 }' > .clara/config.json
printf -- '---\nversion: 1\nid: CLARA-1\ntitle: Discount on the cart total\nstatus: todo\n---\nOrders from 100 get a discount of 10 percent.\n\n## Acceptance criteria\n\n- A total of 100 or more is reduced by 10 percent.\n- A total below 100 stays unchanged.\n' > .clara/tickets/CLARA-1.md
printf '__pycache__/\n' > .gitignore
printf '# Shop\n' > README.md
g add -A; g commit -qm "shop: cart"; g remote add origin ../origin.git; g push -q -u origin main
mergewarden --lang en --role human init >/dev/null 2>&1
python3 -I - <<'E'
import json
p=".mergewarden/config.json";c=json.load(open(p))
c["tests"]=[{"name":"unit","paths":["**"],"command":["python3","-m","unittest","-q"]}]
open(p,"w").write(json.dumps(c,indent=2)+"\n")
E
g add -A; g commit -qm "mergewarden: set up the project"; g push -q origin main
# developer is the default role, so its commands carry no --role; mx names the role.
mx(){ role=$1; shift; echo "\$ mergewarden --role $role $*"; mergewarden --lang en --role $role "$@" 2>&1; echo; }
m(){ role=$1; shift; [ "$role" = developer ] && { echo "\$ mergewarden $*"; mergewarden --lang en "$@" 2>&1; echo; return; }; mx $role "$@"; }
m developer start clara:CLARA-1
R=$(/bin/ls -d $D/shop/.mergewarden/runs/*)
cat_ > $R/analysis.json <<'E'
{"status": "sufficient", "coverage": {"scope": "clear", "data": "clear", "edge-cases": "clear", "non-functional": "clear", "integration": "clear", "boundaries": "clear", "terms": "clear"}, "questions": [], "assumptions": []}
E
cat_ > $R/criteria.json <<'E'
{"criteria": [
  {"id": "CRITERION-1", "text": "A total of 100 or more is reduced by 10 percent.", "strength": "must", "source": "ticket", "evidence": "test"},
  {"id": "CRITERION-2", "text": "A total below 100 stays unchanged.", "strength": "must", "source": "ticket", "evidence": "test"}
]}
E
cat_ > $R/plan.md <<'E'
## Plan
- Goal: Orders from 100 get a discount of 10 percent.
- S1 (reuse): Build on `total` in `cart.py`.
- S2 (test): Unit tests in `test_cart.py` for a total of 100 and of 99 (CRITERION-1, CRITERION-2).
- S3 (code): Apply the discount in `total` in `cart.py` (CRITERION-1, CRITERION-2).
- S4 (docs): Describe the discount in `README.md` (CRITERION-1).
E
m developer check-plan
mx developer approve-plan
m human approve-plan
printf '\n    def test_discount(self):\n        self.assertEqual(total([100]), 90)\n\n    def test_no_discount(self):\n        self.assertEqual(total([99]), 99)\n' >> test_cart.py
m developer test
printf 'def total(prices):\n    amount = sum(prices)\n    return amount * 0.9 if amount >= 100 else amount\n' > cart.py
m developer test
edit(){ sed "$1" test_cart.py > test_cart.tmp && mv test_cart.tmp test_cart.py; }
edit 's/^    def test_sum(self):/    @unittest.skip("flaky")\
    def test_sum(self):/'
printf '\nOrders from 100 get 10 percent off.\n' >> README.md
m developer test
m developer review
echo "# the skip is removed and the outdated expectation corrected"
edit '/@unittest.skip/d'
edit 's/total(\[60, 60\]), 120)/total([60, 60]), 108)/'
m developer test
m developer review
m developer finish
m human confirm-merge-ready
python3 -I - "$R" <<'E'
import json, sys
d = sys.argv[1]
diff = [e["result"]["diff"] for e in map(json.loads, open(d + "/log.jsonl")) if e["action"] == "review"][-1]
j = lambda c, ev, loc: {"criterion": c, "verdict": "met", "evidence": ev, "location": loc}
json.dump({"diff": diff, "judgements": [
    j("CRITERION-1", "test_discount covers a total of 100", "test_cart.py:9"),
    j("CRITERION-2", "test_no_discount covers a total of 99", "test_cart.py:12")]}, open(d + "/acceptance.json", "w"))
E
m human finish
m developer status
m developer timeline
