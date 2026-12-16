#!/usr/bin/env bash
# Install the ai-arena skill (with its scripts and prompts) into the host AI harnesses.
#
# Usage: ./install.sh [--claude] [--opencode] [--bin]
#   no flags     install into Claude Code and OpenCode and link the CLI (all three)
#   --claude     ~/.claude/skills/ai-arena/
#   --opencode   ~/.config/opencode/skills/ai-arena/
#   --bin        ~/.local/bin/ai-arena -> the installed CLI
#
# Skills from extra repositories (AI_ARENA_HOST_SKILL_REPOS in config.env) are linked at the end.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/ai-arena"
if [ "$(uname -s)" != "Linux" ]; then
  echo "warning: ai-arena is developed and tested on Linux only (GNU tools, bash >= 4.4); $(uname -s) is unsupported." >&2
fi
if [ "${BASH_VERSINFO[0]:-0}" -lt 4 ] || { [ "${BASH_VERSINFO[0]}" -eq 4 ] && [ "${BASH_VERSINFO[1]:-0}" -lt 4 ]; }; then
  echo "warning: bash ${BASH_VERSION} found; the scripts need bash 4.4 or newer." >&2
fi
do_claude=0; do_opencode=0; do_bin=0
if [ $# -eq 0 ]; then do_claude=1; do_opencode=1; do_bin=1; fi
for a in "$@"; do
  case "$a" in
    --claude) do_claude=1 ;; --opencode) do_opencode=1 ;; --bin) do_bin=1 ;;
    -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option $a" >&2; exit 1 ;;
  esac
done

install_to() { # dest
  mkdir -p "$1"
  cp -a "$SRC"/. "$1"/
  chmod +x "$1"/scripts/ai-arena "$1"/scripts/worktree-add "$1"/scripts/worktree-remove "$1"/scripts/host-skills-sync
  echo "installed skill to $1"
}

first=""
[ "$do_claude" = "1" ] && { install_to "$HOME/.claude/skills/ai-arena"; first="${first:-$HOME/.claude/skills/ai-arena}"; }
[ "$do_opencode" = "1" ] && { install_to "$HOME/.config/opencode/skills/ai-arena"; first="${first:-$HOME/.config/opencode/skills/ai-arena}"; }

if [ "$do_bin" = "1" ]; then
  mkdir -p "$HOME/.local/bin"
  for tool in ai-arena worktree-add worktree-remove host-skills-sync; do
    target="${first:-$SRC}/scripts/$tool"
    ln -sfn "$target" "$HOME/.local/bin/$tool"
    echo "linked $HOME/.local/bin/$tool -> $target"
  done
  case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: add $HOME/.local/bin to your PATH" ;; esac
fi

mkdir -p "$HOME/.ddev/ai-arena"
if [ ! -f "$HOME/.ddev/ai-arena/config.env" ]; then
  cat > "$HOME/.ddev/ai-arena/config.env" <<'EOF'
# ai-arena defaults for every coordinator project on this host.
# A <project>/ai-arena.env overrides these per project. Every line is optional.

# Candidate panel: comma-separated "harness[:model]" (harness = claude | opencode).
#AI_ARENA_DEFAULT_CANDIDATES=claude,opencode

# Project-manager session (runs in the coordinator's AI container).
#AI_ARENA_PM_HARNESS=claude
#AI_ARENA_PM_MODEL=

# Hard cap on candidates per arena; each one is a full copy of the main environment.
#AI_ARENA_MAX_CANDIDATES=3

# Seconds `ai-arena review` and the candidate reviews before `judge` may take (0 = no limit).
#AI_ARENA_TIMEOUT=7200

# Seconds `ai-arena wait` blocks before giving up (0 = forever).
#AI_ARENA_WAIT_TIMEOUT=0

# Database for new environments: auto (snapshot, then newest backups/ dump, then an
# export of main), snapshot, latest, file:<path>, export, none.
#AI_ARENA_DB=auto

# Start point for new tmp/ branches (default: HEAD of the main repository).
#AI_ARENA_BASE_REF=

# Extra untracked files to copy from the main repo into each environment (';'-separated git pathspecs).
#AI_ARENA_LOCAL_FILES=

# Main environment when it is not <project>/main or <project>/worktree/<x>.
#AI_ARENA_MAIN_ENV=

# Reviewer panel for `ai-arena review`: comma-separated "harness[:model]".
#AI_ARENA_REVIEWERS=claude:opus,opencode

# Who plans a new arena: candidates (one plan each, merged by the PM; the default) or pm
# (one shared plan, the flow before phases). Approaches mode uses pm unless --plan-by says otherwise.
#AI_ARENA_PLAN_BY=candidates

# Once one candidate finishes a phase, the others get this many times its time, then are
# stopped and judged on what they did (0 disables the deadline).
#AI_ARENA_DEADLINE_FACTOR=2
# Floor for that limit, in seconds: a planner that finished in two minutes does not cut the
# others at four.
#AI_ARENA_DEADLINE_MIN=900

# Each finished implementation is reviewed in its own environment by a fresh session of its
# harness and by the other candidates' harnesses (0 disables).
#AI_ARENA_CANDIDATE_REVIEWS=1

# After a review's lead synthesis, a fresh PM session tries to refute the security items
# below high severity and its result is appended to verdict.md (0 disables).
#AI_ARENA_VERIFY_SECURITY=1

# Harnesses that implement in a fresh session, reading their own plan file, instead of
# resuming their planning session (comma separated; empty resumes every harness).
#AI_ARENA_RUN_FRESH=opencode

# Repository a candidate's short "@<branch>" agents pin refers to.
#AI_ARENA_AGENTS_REPO=https://github.com/trebormc/drupal-ai-agents.git

# Extra agent repositories whose skills are linked into the HOST harnesses, for example a
# private one: comma-separated local directories or git URLs (url#ref). Run host-skills-sync
# after changing this. Containers keep using AGENTS_REPOS (ddev-agents-sync).
#AI_ARENA_HOST_SKILL_REPOS=~/repos/my-private-agents
EOF
  echo "wrote $HOME/.ddev/ai-arena/config.env (defaults, all commented)"
fi

bash "${first:-$SRC}/scripts/host-skills-sync"
echo "done. Open your host harness in a coordinator project and run: ai-arena doctor"
