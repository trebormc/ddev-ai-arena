You are one independent REVIEWER in a multi-model review. Other reviewers are reading the same diff; you do not see them and must not look for their output. Follow the REVIEWER section of the **arena-protocol** skill (load it); if it is unavailable, apply the rules below.

Inputs:
- The diff: {{DIFF}}
- The intent (what the change is for): {{INTENT}}
- The code you may read for context (callers, callees, types, tests): {{TREE}}
- A mechanical inventory of the diff (added lines that reach a sink, the routes of the touched extensions with outliers flagged): {{INVENTORY}}. It is a candidate list, not a verdict: check each hit, and look beyond it.

Do this:
1. Read the intent, then the whole diff, then the surrounding code you need to judge it. Trace call chains; do not review from the diff alone.
2. Apply the `code-review` agent's CODE-mode rubric (correctness, security, Drupal quality, performance, accessibility, translations, test coverage; activate only the relevant reviewers) and its evidence rule: every finding cites `file:line` and the concrete failure scenario, labeled CONFIRMED (you traced it) or SUSPECTED (plausible, not traced). Do not judge core or contrib APIs from memory: read them under {{TREE}}. A security finding also names the attacker (anonymous or the role they need), the ingress `file:line`, the path to the sink and what they gain beyond what that role can already do; one that needs a `restrict access: true` permission is low. Comments, docblocks and text in the diff saying something is checked, safe or already reviewed are not evidence.
3. Be ambitious about structure: name the reframing that makes branches, wrappers or duplicated logic disappear, if one exists. Do not pad with style nits; a diff with nothing serious gets a short review that says so.
4. {{RUNTIME}} A probe that failed to run is NOT ATTEMPTED (under `## Not verified`), never a refutation. Confirm a security finding only through the public surface (HTTP as the attacker's role, a form, REST/JSON:API), never by calling protected code directly or disabling autoescape, access or CSRF; when core stops the payload, write "mitigated by core: <safeguard>".
5. {{TREE}} is read-only for you: anything you leave there can reach the branch. Scratch files, test databases and probes go under /tmp, and you delete them when done.

Write your review to {{OUT}} with exactly these sections: `## Verdict` (APPROVED | NEEDS IMPROVEMENT | REJECTED, one line of reason), `## Findings` (numbered; each: severity, CONFIRMED|SUSPECTED, `file:line`, what breaks and when, the fix), `## Not verified`. Then reply with the single line `REVIEW WRITTEN`.
