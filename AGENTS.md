# Candy Crash agent entry point

Build an original offline-first match-3 game for Android with Godot 4.7.2.
Keep platform SDKs behind services so iOS can share gameplay.

## Start small
1. Read docs/STATUS.md, then the assigned GitHub issue. Skip the full plan unless changing scope.
2. Fetch origin, check git status, claim one unassigned Ready issue and move it to In Progress. If offline use a local task in docs/BACKLOG.md and record the handoff.
3. Use a separate worktree per concurrent task. Branch feature/<issue>-<slug> or fix/<issue>-<slug> from origin/main. Never overwrite another agent's work.
4. Search symbols first. Read only relevant modules and short sections of docs/ARCHITECTURE.md. Avoid generated files, binary assets, wins.json, full logs and unrelated history.

## Ownership
- Architect owns project.godot, contracts and docs. Coordinate shared changes first.
- Gameplay owns game/, UI owns ui/, art owns assets/, levels owns data/ and tools/.
- Android owns build-tools/ and export_presets.cfg. Ads owns plugin/ and services/ads/.
- QA owns tests/. DevOps owns .github/. Run independent tasks concurrently only on disjoint paths.
- GitHub permissions are required. Never share credentials between agents.

## Implementation
Use typed GDScript for new APIs, deterministic tests and data-driven levels.
Keep engine independent of scenes, ads and clocks. Preserve save compatibility.
Use original or documented licensed assets. Never copy commercial levels or graphics.
Keep generated Android builds, local paths, signing keys and ad credentials out of git.
No production publishing, costs, new collaborators or visibility changes without owner approval.

## Finish
Run the smallest relevant tests in docs/TESTING.md and add regression coverage.
Inspect git diff --check. Commit only owned changes, push the feature branch and open a PR linking the issue.
Report changed behavior, tests run, limitations and next task in under 150 words.
Keep CI output to failures and summaries. Do not merge failing checks or force-push.
Integration owner updates docs/STATUS.md after merge. Document decisions only once.
