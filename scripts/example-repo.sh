#!/usr/bin/env bash
# Builds and re-runs the public example repository shown on mergewarden.de, for GitHub, GitLab or Clara.
#
# The example repository holds a tiny shop (cart.py) and one ticket: orders from 100 get a discount of
# 10 percent. A real agent works the ticket through mergewarden, the role human approves, and the result is
# a real pull request or merge request. The script makes every step repeatable, for example after a
# new mergewarden release.
#
# Usage: scripts/example-repo.sh <step> [options]
#
# Steps
#   create        Creates the repository (public) and the seed state when it does not exist yet.
#   reset         Sets an existing repository back to the seed state: main is force-pushed, open pull
#                 or merge requests are closed, mergewarden/* branches are deleted, the ticket is
#                 reopened. Destructive; asks for --yes.
#   run           Clones the repository into the work directory, checks it with doctor, starts the
#                 run and lets the agent work until a gate or the end.
#   approve-plan  Records the plan approval (role human). Run it after `run` paused.
#   merge         Has the host merge the request (role human). Takes MERGEWARDEN_MERGE_TOKEN; without it
#                 the host token of the script is used and the output says so. Not for Clara: there
#                 `finish` ends the run.
#   clean         Clears everything a run left behind, so the next run starts from the beginning: open
#                 requests are closed, mergewarden/* branches are deleted, the work directory is removed.
#                 With --delete-repo the repository itself is deleted as well (GitHub needs the scope
#                 delete_repo: `gh auth refresh -s delete_repo`; GitLab may only mark the project for
#                 deletion). The next `all` creates or resets what is missing. Asks for --yes.
#   all           The whole example without a manual step: create or reset (with the branch protection
#                 lifted and set again), run, plan approval, review and acceptance, finish and merge. On
#                 GitHub the repository is deleted and created again first: the numbers of issues and pull
#                 requests do not start over after a reset, and the site links issue 1 and pull request 2.
#                 (A GitLab project is only marked for deletion, so there `all` resets.) The
#                 approvals are given as the role human by this script; mergewarden does not care whether a
#                 script, an agent or a person calls it.
#   continue      Lets the run go on; with --auto-approve it drives the run to the end like `all`.
# Options (or the variable in brackets)
#   --host <kind>     github, gitlab or clara                         [MW_HOST, default github]
#   --repo <path>     owner/name (GitHub) or group/project (GitLab)   [MW_EXAMPLE_REPO]
#   --gitlab-host <h> Host name of the GitLab instance                [MW_GITLAB_HOST, default gitlab.com]
#   --bin <dir>       Directory with the mergewarden binary to use    [MW_BIN, default: PATH]
#   --work <dir>      Work directory for the clone                    [MW_EXAMPLE_WORK]
#   --budget <usd>    Most the agent call may cost                    [MW_BUDGET, default 5]
#   --minutes <n>     Time limit of the agent in minutes              [MW_MINUTES, default 60]
#   --yes             Confirms `reset`, `clean` and `all`
#   --auto-approve    `continue` drives the run to the end instead of one agent call
#   --delete-repo     `clean` deletes the repository too
#   --no-merge        `all` stops at the open request
#
# Differences between the hosts
#   github  gh creates repository and issue; the ticket reference is the issue number; CI is a GitHub
#           Actions workflow. Token: GITHUB_TOKEN, else `gh auth token`.
#   gitlab  glab creates the project; issue and merge requests go through its API; the ticket reference is
#           gitlab:<host>/<project>#<number>; CI is .gitlab-ci.yml. Token: GITLAB_TOKEN, else
#           `glab config get token`.
#   clara   No host: the repository is a local git repository with the ticket CLARA-1 as a file under
#           .clara/tickets/. There is no pull request to open, so the run ends with `finish`, and the
#           pull-request part of the flow is not exercised. --repo is not used; --work is the repository.
#
# The token reaches mergewarden and the host client through the environment, and git through a
# throw-away askpass helper; it is never written to a file or a command line. The agent itself gets no
# token; mergewarden agent keeps it in the broker.
set -euo pipefail
SELF=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")

KIND=${MW_HOST:-github}
REPO=${MW_EXAMPLE_REPO:-}
GLHOST=${MW_GITLAB_HOST:-gitlab.com}
WORK=${MW_EXAMPLE_WORK:-${XDG_CACHE_HOME:-$HOME/.cache}/mergewarden-example}
BIN=${MW_BIN:-}
BUDGET=${MW_BUDGET:-5}
MINUTES=${MW_MINUTES:-60}
YES=no
AUTO=no
NOMERGE=no
DELREPO=no
TICKET_TITLE="Discount on the cart total"
TICKET_BODY=$'Orders from 100 get a discount of 10 percent.\n\n## Umfang\n\n- cart.py\n- test_cart.py\n- README.md\n\n## Abnahmekriterien\n\n- A total of 100 or more is reduced by 10 percent.\n- A total below 100 stays unchanged.\n'

die(){ echo "error: $*" >&2; exit 1; }
say(){ echo "==> $*"; }

STEP=${1:-}; [ -n "$STEP" ] || { sed -n '2,62p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
shift
ARGS=("$@")
while [ $# -gt 0 ]; do
  case $1 in
    --host) KIND=$2; shift 2;;
    --repo) REPO=$2; shift 2;;
    --gitlab-host) GLHOST=$2; shift 2;;
    --bin) BIN=$2; shift 2;;
    --work) WORK=$2; shift 2;;
    --budget) BUDGET=$2; shift 2;;
    --minutes) MINUTES=$2; shift 2;;
    --yes) YES=yes; shift;;
    --auto-approve) AUTO=yes; shift;;
    --no-merge) NOMERGE=yes; shift;;
    --delete-repo) DELREPO=yes; shift;;
    *) die "unknown option: $1";;
  esac
done

case $KIND in
  github) : "${REPO:=HenryJobst/mergewarden-example}"; CLI=gh;;
  gitlab) [ -n "$REPO" ] || die "--repo <group/project> is required for gitlab"; CLI=glab;;
  clara) CLI=;;
  *) die "unknown host: $KIND (github, gitlab, clara)";;
esac

[ -z "$BIN" ] || PATH="$(cd "$BIN" && pwd):$PATH"
command -v mergewarden >/dev/null || die "mergewarden not found; pass --bin <dir>"
command -v git >/dev/null || die "git not found"
[ -z "$CLI" ] || command -v "$CLI" >/dev/null || die "$CLI not found"

case $KIND in
  github)
    export GITHUB_TOKEN=${GITHUB_TOKEN:-$(gh auth token)}
    PUSH_USER=x-access-token; PUSH_TOKEN=$GITHUB_TOKEN
    REMOTE="https://github.com/$REPO.git";;
  gitlab)
    export GITLAB_TOKEN=${GITLAB_TOKEN:-$(glab config get token --host "$GLHOST")}
    PUSH_USER=oauth2; PUSH_TOKEN=$GITLAB_TOKEN
    REMOTE="https://$GLHOST/$REPO.git"
    ENC=$(python3 -I -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1],safe=""))' "$REPO");;
esac
say "mergewarden $(mergewarden --version | awk '{print $2}'), $KIND ${REPO:+$REPO}"

# git over https with the token from the environment, not from a command line or a file of the repository
ASKPASS=$(mktemp); trap 'rm -f "$ASKPASS"' EXIT
printf '#!/bin/sh\ncase "$1" in Username*) echo "$MW_PUSH_USER";; *) echo "$MW_PUSH_TOKEN";; esac\n' > "$ASKPASS"
chmod 700 "$ASKPASS"
gitx(){
  MW_PUSH_USER=${PUSH_USER:-} MW_PUSH_TOKEN=${PUSH_TOKEN:-} GIT_ASKPASS=$ASKPASS GIT_TERMINAL_PROMPT=0 \
    git -c credential.helper= "$@"
}

# GitLab API through glab (the token stays in glab's environment)
glapi(){ glab api --hostname "$GLHOST" "$@"; }
jfield(){ python3 -I -c 'import json,sys;d=json.load(sys.stdin);print(" ".join(str(x.get(sys.argv[1],"")) for x in d))' "$1"; }

# Picks the ticket that this script wrote: made by the current user (the callers filter by author) and with
# exactly our text. A ticket of a stranger with the same title never gets to the agent. Reads JSON on stdin;
# $1 names the number field, $2 the text field.
own_ticket(){
  MW_BODY=$TICKET_BODY MW_TITLE=$TICKET_TITLE python3 -I -c 'import json,os,sys
n,b=sys.argv[1:3]
by_title=len(sys.argv)>3          # a third argument names the title field: match by title, to update an old text
for x in json.load(sys.stdin):
    if by_title:
        ok=(x.get(sys.argv[3]) or "").strip()==os.environ["MW_TITLE"]
    else:
        ok=(x.get(b) or "").strip()==os.environ["MW_BODY"].strip()
    if ok:
        print(x[n]); break' "$@"
}

# The work directory has to be ours, and (not for Clara) has to come from the example repository.
check_work(){
  [ -d "$WORK/.git" ] || die "no repository in $WORK; run first"
  [ -O "$WORK" ] || die "$WORK is not owned by you"
  [ "$KIND" = clara ] || [ "$(git -C "$WORK" remote get-url origin 2>/dev/null)" = "$REMOTE" ] \
    || die "origin of $WORK is not $REMOTE"
}

# Empties $WORK, but only when it is empty or marked as a work directory of this script.
fresh_work(){
  if [ -e "$WORK" ] && [ -n "$(ls -A "$WORK" 2>/dev/null)" ] && [ ! -e "$WORK/.git/mw-example" ]; then
    die "$WORK exists and is not a work directory of this script; remove it or pass another --work"
  fi
  rm -rf "$WORK"; mkdir -p "$WORK"; chmod 700 "$WORK"
}

# --- seed ----------------------------------------------------------------------------------------

# Writes the seed files into the current directory (a fresh git repository).
write_seed(){
  printf 'def total(prices):\n    return sum(prices)\n' > cart.py
  printf 'import unittest\nfrom cart import total\n\nclass CartTest(unittest.TestCase):\n    def test_sum(self):\n        self.assertEqual(total([60, 60]), 120)\n\n\nif __name__ == "__main__":\n    unittest.main()\n' > test_cart.py
  printf '__pycache__/\n.mergewarden/runs/\n' > .gitignore
  cat > README.md <<'E'
# mergewarden example

A tiny shop (`cart.py`) and one ticket: orders from 100 get a discount of 10 percent.

An agent works the ticket through [mergewarden](https://mergewarden.de). The request shows what that
looks like: a plan that needs the approval of the role human, acceptance criteria with tests, a review, and a merge that
only the role human can release. The repository is rebuilt for every release of mergewarden, so the history
changes; the request you see belongs to the release named in its description.

Run the tests: `python3 -m unittest -q`
E
  case $KIND in
    github)
      mkdir -p .github/workflows
      cat > .github/workflows/test.yml <<'E'
name: test
on:
  pull_request:
  push:
    branches: [main]
jobs:
  unit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: python3 -m unittest -q
E
      ;;
    gitlab)
      cat > .gitlab-ci.yml <<'E'
unit:
  image: python:3-slim
  script:
    - python3 -m unittest -q
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
E
      ;;
    clara)
      mkdir -p .clara/tickets
      echo '{ "version": 1 }' > .clara/config.json
      printf -- '---\nversion: 1\nid: CLARA-1\ntitle: %s\nstatus: todo\n---\n%s' "$TICKET_TITLE" "$TICKET_BODY" > .clara/tickets/CLARA-1.md
      ;;
  esac
}

# Commits the seed and the mergewarden setup; the caller has set user.name and user.email.
seed_commit(){
  git add -A
  git commit -q -m "shop: cart"
  mergewarden --lang en --role human init >/dev/null
  python3 -I - <<'E'
import json
p = ".mergewarden/config.json"
c = json.load(open(p))
c["tests"] = [{"name": "unit", "paths": ["**"], "command": ["python3", "-m", "unittest", "-q"]}]
open(p, "w").write(json.dumps(c, indent=2) + "\n")
E
  git add -A
  git commit -q -m "mergewarden: set up the project"
}

# Builds the seed in a temporary directory and force-pushes it to main (clara: builds the repository in $WORK).
push_seed(){
  local tmp
  if [ "$KIND" = clara ]; then
    fresh_work; ( cd "$WORK" && git init -q -b main && touch .git/mw-example && write_seed && seed_commit )
    return
  fi
  tmp=$(mktemp -d)
  # the remote is set before init, so that init can create the labels at the host
  ( cd "$tmp" && git init -q -b main && git remote add origin "$REMOTE" && write_seed \
      && seed_commit && gitx push -q --force origin main )
  rm -rf "$tmp"
}

# --- host operations -----------------------------------------------------------------------------

repo_exists(){
  case $KIND in
    github) gh repo view "$REPO" >/dev/null 2>&1;;
    gitlab) glapi "projects/$ENC" >/dev/null 2>&1;;
    clara) [ -d "$WORK/.git" ];;
  esac
}

repo_create(){
  case $KIND in
    github) gh repo create "$REPO" --public \
              --description "Example project for mergewarden: one issue, one real pull request" >/dev/null;;
    gitlab) local ns=${REPO%/*} name=${REPO##*/} nsid
            nsid=$(glapi "namespaces?search=$ns" | python3 -I -c 'import json,sys;d=json.load(sys.stdin);print(next(x["id"] for x in d if x["full_path"]==sys.argv[1]))' "$ns")
            glapi -X POST projects -f "name=$name" -f "path=$name" -f "namespace_id=$nsid" \
              -f visibility=public -f default_branch=main \
              -f "description=Example project for mergewarden: one issue, one real merge request" >/dev/null;;
    clara) :;;
  esac
}

# Creates or reopens the one ticket; prints the ticket reference that mergewarden takes.
ensure_ticket(){
  local n
  case $KIND in
    github)
      n=$(gh issue list --repo "$REPO" --state all --author "@me" --limit 100 --json number,body,title | own_ticket number body title)
      if [ -n "$n" ]; then
        gh issue edit "$n" --repo "$REPO" --title "$TICKET_TITLE" --body "$TICKET_BODY" >/dev/null
        gh issue reopen "$n" --repo "$REPO" >/dev/null 2>&1 || true
      else
        n=$(gh issue create --repo "$REPO" --title "$TICKET_TITLE" --body "$TICKET_BODY" | sed 's|.*/||')
      fi
      echo "github:$REPO#$n";;
    gitlab)
      n=$(glapi "projects/$ENC/issues?state=all&scope=created_by_me&search=$(python3 -I -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1]))' "$TICKET_TITLE")" | own_ticket iid description title)
      if [ -n "$n" ]; then
        glapi -X PUT "projects/$ENC/issues/$n" -f "title=$TICKET_TITLE" -f "description=$TICKET_BODY" -f state_event=reopen >/dev/null
      else
        n=$(glapi -X POST "projects/$ENC/issues" -f "title=$TICKET_TITLE" -f "description=$TICKET_BODY" | jfield iid)
      fi
      echo "gitlab:$GLHOST/$REPO#$n";;
    clara) echo "clara:CLARA-1";;
  esac
}

# The ticket reference of an existing ticket, without changing it.
ticket_ref(){
  local n
  case $KIND in
    github) n=$(gh issue list --repo "$REPO" --state all --author "@me" --limit 100 --json number,body | own_ticket number body)
            [ -z "$n" ] || echo "github:$REPO#$n";;
    gitlab) n=$(glapi "projects/$ENC/issues?state=all&scope=created_by_me&search=$(python3 -I -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1]))' "$TICKET_TITLE")" | own_ticket iid description)
            [ -z "$n" ] || echo "gitlab:$GLHOST/$REPO#$n";;
    clara) echo "clara:CLARA-1";;
  esac
}

close_requests(){
  local n
  case $KIND in
    github) for n in $(gh pr list --repo "$REPO" --state open --json number --jq '.[].number'); do
              gh pr close "$n" --repo "$REPO" --comment "Closed: the example is rebuilt for a new release." >/dev/null
            done;;
    gitlab) for n in $(glapi "projects/$ENC/merge_requests?state=opened" | jfield iid); do
              glapi -X PUT "projects/$ENC/merge_requests/$n" -f state_event=close >/dev/null
            done;;
  esac
}

delete_branches(){
  local b
  case $KIND in
    github) for b in $(gh api "repos/$REPO/branches" --paginate --jq '.[].name' | grep '^mergewarden/' || true); do
              gh api -X DELETE "repos/$REPO/git/refs/heads/$b" >/dev/null
            done;;
    gitlab) for b in $(glapi "projects/$ENC/repository/branches?per_page=100&search=mergewarden" | jfield name | tr ' ' '\n' | grep '^mergewarden/' || true); do
              glapi -X DELETE "projects/$ENC/repository/branches/$(python3 -I -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1],safe=""))' "$b")" >/dev/null
            done;;
  esac
}

# Branch protection of main: a request is required, nobody pushes to main directly.
protect(){
  case $KIND in
    github) printf '%s' '{"required_status_checks":null,"enforce_admins":false,"required_pull_request_reviews":{"required_approving_review_count":0,"dismiss_stale_reviews":true},"restrictions":null,"allow_force_pushes":false}' \
              | gh api -X PUT "repos/$REPO/branches/main/protection" --input - >/dev/null;;
    gitlab) unprotect
            glapi -X POST "projects/$ENC/protected_branches" -f name=main -f push_access_level=0 \
              -f merge_access_level=30 -f allow_force_push=false >/dev/null;;
  esac
}
unprotect(){
  case $KIND in
    github) gh api -X DELETE "repos/$REPO/branches/main/protection" >/dev/null 2>&1 || true;;
    gitlab) glapi -X DELETE "projects/$ENC/protected_branches/main" >/dev/null 2>&1 || true;;
  esac
}

# Phase of the run in $WORK: planning, implementation, merge-request, done, or empty.
run_phase(){
  mergewarden --lang en --role human status 2>/dev/null | head -1 \
    | sed -n 's/.*| phase \([A-Za-z ]*\) |.*/\1/p' | tr 'A-Z ' 'a-z-'
}

# Runs one agent role; its exit code is not the verdict, the phase of the run is.
# open-mr needs the broker, so it runs as the command of `mergewarden agent`; the agent model is not involved.
open_mr(){
  mergewarden --lang en agent "$1" --role developer --non-interactive --time-limit 5 \
    -- mergewarden --lang en --role developer open-mr >/dev/null 2>&1 || true
}

agent_role(){
  local role=$1 ref=$2 budget=$3
  # The agent reports "failed" whenever the run did not leave its phase, which is normal inside the
  # implementation phase; the phase is what counts, so the script prints that instead.
  mergewarden --lang en agent "$ref" --role "$role" --non-interactive \
    --time-limit "$MINUTES" --harness claude-code --budget "$budget" >/dev/null 2>&1 || true
  say "agent $role done; phase: $(run_phase)"
}

# Proves the tests per criterion: the developer role (the reviewer may not run `mutate`) writes one mutant at a time (mutation.json), `mutate` has the tests
# judge it in a copy of the tree. Without it `finish` notes "no caught mutant for CRITERION-n" in the run record.
MUTATE_PROMPT='Additional task for this start, now that tests, review and acceptance are done and the code is final: for every criterion of the run, write one mutant into mutation.json in the run directory (the format is in `mergewarden mutate --help`). Each mutant is a small change to the code that this criterion is about, in the lines the diff adds or changes, not to code the diff leaves as it is: a comparison turned around (`>=` to `>`), a constant or an operator changed. Every criterion gets its own mutant with its own diff; one mutant for several criteria does not count. Run `mergewarden mutate` for it, with no command when the project configures its tests. Do the next criterion only after the result of the one before. A mutant that survives means the tests miss the criterion: report it and do not change code or tests.'
mutate_role(){
  mergewarden --lang en agent "$1" --role developer --non-interactive --time-limit "$MINUTES" \
    --harness claude-code --budget 2 --prompt-append "$MUTATE_PROMPT" >/dev/null 2>&1 || true
  say "agent developer (mutants) done; phase: $(run_phase)"
}

# Drives the run through its phases without a person: the gates that need the role human are passed as
# that role by this script. Stops after 14 rounds; a rework cycle (finding, fix, new acceptance) takes a few.
drive(){
  local ref=$1 phase last="" same=0 round
  cd "$WORK"
  for round in $(seq 1 14); do
    phase=$(run_phase)
    say "round $round: phase ${phase:-unknown}"
    if [ "$phase" = "$last" ]; then same=$((same+1)); else same=0; fi
    [ "$same" -lt 7 ] || die "the run stays in $phase; read: mergewarden --role human status"
    last=$phase
    case $phase in
      planning)
        if ls .mergewarden/runs/*/plan.md >/dev/null 2>&1; then
          mergewarden --lang en --role human approve-plan
        else
          agent_role developer "$ref" "$BUDGET"
        fi;;
      implementation)
        # open-mr under the broker (no model): it succeeds once tests, review and acceptance fit the diff
        open_mr "$ref"
        [ "$(run_phase)" = implementation ] || continue
        # otherwise the developer implements or fixes, then review and acceptance judge the new diff
        agent_role developer "$ref" "$BUDGET"
        mergewarden --lang en --role developer review >/dev/null || true
        agent_role reviewer "$ref" 2
        mutate_role "$ref";;
      merge-request)
        sleep 20   # the pipeline of the request may still run
        mergewarden --lang en --role human confirm-merge-ready || true
        mergewarden --lang en --role human finish;;
      done) return 0;;
      *) die "unknown phase: ${phase:-none}";;
    esac
  done
  die "the run did not reach done in 14 rounds"
}

agent(){
  local ref=$1 code
  set +e
  mergewarden --lang en agent "$ref" --role developer --non-interactive \
    --time-limit "$MINUTES" --harness claude-code --budget "$BUDGET"
  code=$?
  set -e
  case $code in
    0) if [ "$KIND" = clara ]; then say "run ended; close it with: mergewarden --role developer finish"
       else say "request reached; review it, then: $0 merge --host $KIND"; fi;;
    3) say "paused at a gate. Read the plan under $WORK/.mergewarden/runs/*/plan.md, then: $0 approve-plan --host $KIND";;
    4) say "limit used up";;
    *) say "agent failed (exit code $code)";;
  esac
  return $code
}

# --- steps ---------------------------------------------------------------------------------------

case $STEP in
  create)
    ! repo_exists || die "the repository exists; use reset"
    say "creating the repository"
    repo_create
    push_seed
    say "ticket $(ensure_ticket)"
    say "protecting main"; protect
    say "done; next: $0 run --host $KIND"
    ;;

  reset)
    [ "$YES" = yes ] || die "reset force-pushes main and closes requests; add --yes"
    repo_exists || die "the repository does not exist; use create"
    if [ "$KIND" != clara ]; then
      say "closing open requests"; close_requests
      say "deleting mergewarden/* branches"; delete_branches
      say "lifting the protection of main, force-pushing the seed"; unprotect
    fi
    push_seed
    say "ticket $(ensure_ticket)"
    [ "$KIND" = clara ] || { fresh_work; rmdir "$WORK"; }
    say "protecting main"; protect
    say "done; next: $0 run --host $KIND"
    ;;

  run)
    # the host lists a new issue only after a moment, so look a few times before giving up
    REF=""
    for _ in 1 2 3 4 5 6; do
      REF=$(ticket_ref); [ -z "$REF" ] || break
      sleep 5
    done
    [ -n "$REF" ] || die "no ticket found; use create or reset"
    if [ "$KIND" != clara ]; then fresh_work; gitx clone -q "$REMOTE" "$WORK"; touch "$WORK/.git/mw-example"; fi
    [ -d "$WORK/.git" ] || die "no repository in $WORK; use create"
    cd "$WORK"
    say "doctor"
    mergewarden --lang en --role human doctor || echo "(doctor reported findings; read them before you go on)"
    say "start $REF"
    mergewarden --lang en --role developer start "$REF"
    say "agent (budget $BUDGET USD, $MINUTES minutes); it stops at the plan gate"
    agent "$REF"
    ;;

  approve-plan)
    check_work
    cd "$WORK"
    mergewarden --lang en --role human approve-plan
    say "now: $0 continue --host $KIND"
    ;;

  continue)
    check_work
    cd "$WORK"
    if [ "$AUTO" = yes ]; then drive "$(ticket_ref)"; else agent "$(ticket_ref)"; fi
    ;;

  merge)
    [ "$KIND" != clara ] || die "Clara has no request to merge; end the run with finish"
    check_work
    if [ -z "${MERGEWARDEN_MERGE_TOKEN:-}" ]; then
      say "MERGEWARDEN_MERGE_TOKEN is not set; the host token of this script merges (acceptable for the example only)"
      export MERGEWARDEN_MERGE_TOKEN=$PUSH_TOKEN
    fi
    cd "$WORK"
    [ "$(run_phase)" = done ] || { mergewarden --lang en --role human confirm-merge-ready || true; mergewarden --lang en --role human finish; }
    # the host may still be processing the push of the run record ("the head of the merge request changed")
    for attempt in 1 2 3; do
      mergewarden --lang en --role human merge && break
      [ "$attempt" -lt 3 ] || die "the merge did not go through after 3 attempts"
      say "merge not accepted yet; trying again in 20 seconds"; sleep 20
    done
    ;;

  clean)
    [ "$YES" = yes ] || die "clean closes requests and removes branches and the work directory; add --yes"
    if [ "$KIND" != clara ] && repo_exists; then
      say "closing open requests"; close_requests
      say "deleting mergewarden/* branches"; delete_branches
      if [ "$DELREPO" = yes ]; then
        say "deleting the repository"
        case $KIND in
          github) gh repo delete "$REPO" --yes || die "deleting failed; grant the scope with: gh auth refresh -s delete_repo";;
          gitlab) glapi -X DELETE "projects/$ENC" >/dev/null;;
        esac
      fi
    fi
    say "removing the work directory"
    if [ -e "$WORK" ]; then fresh_work; rmdir "$WORK"; fi
    say "clean; the next run can start from the beginning: $0 all --yes"
    ;;

  all)
    [ "$YES" = yes ] || die "all rebuilds the example (reset force-pushes main); add --yes"
    self(){ "$SELF" "$@" ${ARGS[@]+"${ARGS[@]}"}; }
    if repo_exists && [ "$KIND" = github ]; then
      say "deleting the repository: the numbers of issues and pull requests would go on counting"
      self clean --delete-repo
      for _ in 1 2 3 4 5 6 7 8 9 10; do repo_exists || break; sleep 3; done
      ! repo_exists || die "the repository is still there after deleting it"
    fi
    if repo_exists; then self reset; else self create; fi
    self run || true   # exit code 3 means paused at the plan gate, which drive passes
    [ -d "$WORK/.git" ] || die "the run did not start; read the output above"
    drive "$(cd "$WORK" && ticket_ref)" || die "the run stopped before the end"
    if [ "$KIND" != clara ] && [ "$NOMERGE" = no ]; then self merge; fi
    say "all done"
    ;;

  *) die "unknown step: $STEP (create, reset, run, approve-plan, continue, merge, clean, all)";;
esac
