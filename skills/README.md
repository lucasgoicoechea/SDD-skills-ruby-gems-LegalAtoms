# Project Skills

Selected Codex skills are vendored here as process references for the questionnaire evaluation engine assignment. These files are not runtime dependencies of the Ruby script.

## Selection summary

| Skill | Category | Reason |
|---|---|---|
| `cognitive-doc-design` | Used | Documentation structure, diagrams, review path, and low-cognitive-load delivery artifacts. |
| `work-unit-commits` | Used | Phase slicing and keeping implementation, tests, and documentation in reviewable units. |
| `skill-registry` | Used | Local indexing of project-relevant skills and exact `SKILL.md` paths. |
| `judgment-day` | Recommended | Fresh adversarial review before final packaging or submission. |
| `sdd-init` | Recommended from scratch | Project discovery, testing capability detection, and workflow setup. |
| `sdd-explore` | Recommended from scratch | Initial exploration before committing to implementation direction. |
| `sdd-propose` | Recommended from scratch | Proposal-level framing for assignment intent and scope. |
| `sdd-spec` | Recommended from scratch | Requirement and scenario formalization before coding. |
| `sdd-design` | Recommended from scratch | Technical design for architecture, IR, evaluation, and rendering boundaries. |
| `sdd-tasks` | Recommended from scratch | Task breakdown with review workload forecasting. |
| `sdd-apply` | Recommended from scratch | Implementation batches with progress tracking. |
| `sdd-verify` | Recommended from scratch | Verification against specs, design, tasks, and tests. |
| `sdd-archive` | Recommended from scratch | Final state capture after completion. |

## skills.sh inspection

No `skills.sh` file was found in the project workspace, `.codex` skill directory, `Documents`, or `Downloads` search scope. No external skill download script was available to inspect.

Related shell scripts were found only under temporary plugin caches, but none matched `skills.sh` or appeared relevant to this Ruby questionnaire assignment.

## Better-fit assessment

| Need | Best available skill | Notes |
|---|---|---|
| Documentation and diagrams | `cognitive-doc-design` | Strongest match for the current documentation-heavy delivery. |
| Phase-based implementation | `work-unit-commits` | Useful even without Git commits because phases remain reviewable units. |
| End-to-end SDD from zero | `sdd-init` through `sdd-archive` | Useful if the assignment were restarted with a formal SDD workflow. |
| Final review | `judgment-day` | Useful before zipping/submitting to catch gaps with fresh context. |
| Ruby/RSpec-specific testing | No exact skill available | No installed Ruby testing skill was found. Existing `go-testing` is not applicable. |

## Usage guidance

- Runtime assignment code should not import anything from this folder.
- Documentation decisions should continue to live in `DECISIONS.md` and `docs/`.
- Skills in this folder should be treated as workflow references, not product documentation.
- Submission packaging can include or exclude this folder depending on whether process artifacts are desired in the final zip.
