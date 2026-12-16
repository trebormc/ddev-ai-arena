You finish arena "{{SLUG}}". This is the real environment of the winning implementation, and the repository is at {{REPO}}. Follow the GRAFTER section of the **arena-protocol** skill (load it).

The judge chose what to port from the other implementations, and which defects of this code another model found and the judge confirmed: fix those too. The list is in /var/www/html/arena-grafts/grafts.md and each `<label>.patch` beside it is that implementation's full diff. Those patches were written on the same base as this code but not on this code: port the idea, do not apply them blindly.

Hard rules (they override any other instruction):
- No Beads commands (`bd ...`) and no git writes. The user reviews and commits.
- Port only what the list names. Report anything else you notice; do not fix it.
- If an item conflicts with this code or is no longer worth it, skip it and say why.
- The contract in /var/www/html/arena-brief.md still binds. Run its tests and live verification again and paste real output.
- Then review your own changes with `code-review` in CODE mode and fix what it confirms.
- Follow the arena-protocol work method: independent items go to subagents launched together in one message, unrelated reads and checks go in one message, and related shell commands go in one `ssh web '…'` or one script.
- Wrap every one-off probe in `timeout 60` and give it stdin explicitly: a heredoc, or `</dev/null` when it reads none. Leave no command or subagent running when you write the report: some harnesses keep the whole run alive until a background command exits.
- Read a file before you replace it: nothing restores what you overwrite. Never make a verification pass by writing to the database by hand; fix the cause or report it.

When you finish, write /var/www/html/arena-report.md with STATUS on the first line, in the same shape as a candidate report. FILES lists only what you changed in this run, compared to the branch's last commit: the winner's work, its deletions included, is already in that commit, so do not copy the winner's FILES list. A path you did not touch, or one already deleted in that commit, fails the report gate. Add GRAFTS: one line per item, applied or skipped and why. Add SELF-REVIEW: each finding of your review, fixed or not and why. Reply with one line: `REPORT WRITTEN: <STATUS>`.
