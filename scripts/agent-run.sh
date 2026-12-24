#!/usr/bin/env bash
# Records the run with a real agent (Claude Code) shown on mergewarden.de. Both steps use the role
# human; read the plan before you start the second one. The recording is in scripts/agent-run.txt.
#
# Usage: scripts/agent-run.sh gate    <directory with the mergewarden binary> <work directory> <owner/name>
#        scripts/agent-run.sh approve <directory with the mergewarden binary> <work directory>
#
#   gate     Creates the public GitHub repository <owner/name> with one ticket, or with MW_RESET=yes
#            sets an existing one back (destructive), and starts the run and the agent. The agent stops at the plan gate; the plan is printed. `mergewarden agent`
#            needs a real host, so a local project does not do.
#   approve  Approves the plan (role human), starts the agent once more and prints the timeline.
#
# Both steps write their output to <work directory>.txt as well. Each starts one agent call, limited to
# MW_BUDGET dollars (default 2) and MW_MINUTES minutes (default 30).
set -euo pipefail

STEP=${1:-}; BIN=${2:-}; WORK=${3:-}; REPO=${4:-}
[ -n "$STEP" ] && [ -n "$BIN" ] && [ -n "$WORK" ] || { sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
HERE=$(cd "$(dirname "$0")" && pwd)
BIN=$(cd "$BIN" && pwd)
PATH=$BIN:$PATH
BUDGET=${MW_BUDGET:-2}
MINUTES=${MW_MINUTES:-30}
EXAMPLE=HenryJobst/mergewarden-example   # the example the site links to; never recorded over
export GITHUB_TOKEN=${GITHUB_TOKEN:-$(gh auth token)}

# Replaces the JSON of Claude Code by the answer of the agent: the rest holds session ids and token counts.
answer(){
  python3 -I -c 'import json, sys
for line in sys.stdin:
    try:
        d = json.loads(line)
        line = "# answer of the agent\n" + d["result"] + "\n# end of the answer\n"
    except (ValueError, KeyError, TypeError):
        pass
    sys.stdout.write(line); sys.stdout.flush()'
}
# Prints the command, runs it in English and prints an exit code other than 0; never ends the script.
m(){
  local code=0
  echo "\$ mergewarden $*"
  mergewarden --lang en "$@" 2>&1 | answer || code=$?
  [ "$code" = 0 ] || echo "(exit code $code)"
  echo
}
agent(){
  m agent "$TICKET" --role developer --non-interactive --time-limit "$MINUTES" --harness claude-code --budget "$BUDGET"
}

gate(){
  local step=create out
  [ "${MW_RESET:-no}" = no ] || step="reset --yes"
  # shellcheck disable=SC2086
  out=$("$HERE/example-repo.sh" $step --host github --repo "$REPO" --bin "$BIN" --work "$WORK")
  echo "$out" >&2
  # The ticket that example-repo.sh wrote itself (it checks author and text), never just issue 1: in a public
  # repository that could be the text of a stranger. The full reference, as a bare number is a local ticket.
  TICKET=$(sed -n 's/^==> ticket \(github:.*#[0-9][0-9]*\)$/\1/p' <<<"$out")
  [ -n "$TICKET" ] || { echo "error: example-repo.sh named no ticket" >&2; exit 1; }
  git clone -q "https://github.com/$REPO.git" "$WORK"
  touch "$WORK/.git/mw-example"   # lets `example-repo.sh clean` remove the directory
  cd "$WORK"
  echo "$TICKET" > .git/mw-ticket   # for the step approve
  echo
  m start "$TICKET"
  agent
  echo "# plan.md"
  cat .mergewarden/runs/*/plan.md
}

approve(){
  cd "$WORK"
  [ -s .git/mw-ticket ] || { echo "error: no ticket recorded in $WORK; run the step gate first" >&2; exit 1; }
  TICKET=$(cat .git/mw-ticket)
  m --role human approve-plan
  agent
  m status
  m timeline
}

case $STEP in
  gate)
    [ -n "$REPO" ] || { echo "error: name the repository to create (owner/name)" >&2; exit 2; }
    [ "$REPO" != "$EXAMPLE" ] || { echo "error: $EXAMPLE is the example of the site; use another name" >&2; exit 2; }
    [ ! -e "$WORK" ] || { echo "error: $WORK exists" >&2; exit 2; }
    gate | tee "$WORK.txt";;
  approve) approve | tee -a "$WORK.txt";;
  *) echo "error: unknown step: $STEP (gate, approve)" >&2; exit 2;;
esac
