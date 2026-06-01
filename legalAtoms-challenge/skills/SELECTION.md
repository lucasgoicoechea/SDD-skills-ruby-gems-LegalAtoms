# Skill Selection Notes

Skill selection for the questionnaire evaluation engine is based on three concerns: architecture clarity, implementation discipline, and final verification.

## Used during current work

| Skill | Applied to |
|---|---|
| `cognitive-doc-design` | README, decisions, diagrams, architecture notes, and implementation journal. |
| `work-unit-commits` | Phase boundaries and keeping code, tests, and docs together. |
| `skill-registry` | Project-level skill inventory and exact path indexing. |

## Recommended if starting from zero

A full SDD path would be suitable if the project were restarted from the initial assignment prompt.

```text
sdd-init
  -> sdd-explore
  -> sdd-propose
  -> sdd-spec + sdd-design
  -> sdd-tasks
  -> sdd-apply
  -> sdd-verify
  -> sdd-archive
```

Expected benefit:
A more formal artifact trail would exist before code, including proposal, spec, design, tasks, implementation progress, verification report, and archive report.

Tradeoff:
More process overhead would be introduced for a small coding assignment. The current phase-based approach is lighter while preserving the most valuable parts: explicit decisions, diagrams, schema, tests, and implementation journal.

## Final review recommendation

`judgment-day` should be used before final delivery. A blind review can check whether the assignment requirements are actually met, whether documentation overclaims implementation status, and whether the code remains readable under time pressure.
