PLAN the arena "{{SLUG}}".

Task, as the user stated it:
{{TASK}}

Candidate labels that will work on it in parallel, each in its own isolated copy of this project: {{CANDIDATES}}

{{APPROACHES}}

Do this now, all of it IN THE FOREGROUND of this turn: never hand the plan to a background subagent (the harness kills background work when the turn ends and the brief is never written).
1. Run the Plan step exactly as your orchestrator instructions prescribe (CLAUDE.md in Claude Code, AGENTS.md in OpenCode): invoke `code-review` in PLAN mode with the task as an OUTCOME, stating that this is an arena contract at the altitude the **arena-protocol** skill defines (no implementation bodies: candidates must design and write the code themselves, or the arena compares nothing), the relevant paths (use `code-explorer` to locate them), and any constraints. Each candidate is ONE implementer that owns the whole contract: do not put a "work split", "parallel implementers" or per-implementer file table in the brief (that split is the candidate's own internal delegation, never part of the contract). Before a fact binds the candidates, read the code that proves it (see "Brief facts the PM must check" in arena-protocol); what you cannot prove goes in the brief as ASSUMED. Resolve every Open Question yourself from the codebase; if one truly needs the user, do not write the brief: reply with VERDICT: ASK_USER and the question.
2. Write the brief to {{ARENA}}/brief.md following the BRIEF FORMAT of the **arena-protocol** skill: the Implementation Contract at the altitude that skill defines, a MECHANICAL RUBRIC of 3-6 yes/no checks a reviewer can verify from a diff and gate logs, the LIVE VERIFICATION the candidate must run and paste as evidence, the constraints (no Beads commands, no git commits, touch only the listed paths, and one explicit line `Config changes: allowed` or `Config changes: not allowed`, which the config gate reads), and the REPORT FORMAT the candidate must write to /var/www/html/arena-report.md.
3. Reply with a two-line summary of the chosen approach and the trailer with VERDICT: DONE (or ASK_USER).
