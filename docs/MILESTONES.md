# How it was built

ingestd is built one milestone at a time. Each milestone adds one guarantee or one usable piece,
then ends with experiments that break the system on purpose. What they expose explains why the next
milestone is needed. A milestone is tagged `milestone-N` once its gate test passes, so any of them
can be checked out and run again.

Milestones 0 to 9 are the minimum version: a deployed service with an API, a CLI and guarantees 1
to 7. Guarantees are numbered as in the [README](../README.md#guarantees).

| Milestone | Git tag | What it adds | Guarantee gained | What its experiments exposed |
|---|---|---|---|---|
| [0. Go refresh and skeleton](#milestone-0-go-refresh-and-skeleton) | `milestone-0` | The repository, CI, a local PostgreSQL | None yet | |
| 1. Fake fleet supplier | `milestone-1` | A supplier that misbehaves on demand, the same way every time, with its own clock | None: it is the test harness | |
| 2. Schema, run state machine, bounded waits | `milestone-2` | The tables, the run state machine, a time limit on every database wait | 4, through a unique index | |
| 3. Full import, publish, change log | `milestone-3` | Staging, a publish in one transaction, the ordered change log | 1 and 7 | |
| 4. Leases, crash safety, resume | `milestone-4` | Leases and fencing, resume, kill and pause tests | 2 and 3 | |
| 5. Pipeline and scheduling | `milestone-5` | Prefetching, rate limits, a scheduler that is safe on several replicas | 4, across replicas | |
| 6. Validation and rejection | `milestone-6` | Reason codes, raw evidence, the rejection threshold | 5 | |
| 7. Incremental mode and deletions | `milestone-7` | Watermarks, tombstones, the deletion guard | 6 | |
| 8. Read API and CLI | `milestone-8` | Records, changes and freshness over HTTP; runs from the API | 8, through the API | |
| 9. Deployment | `milestone-9` | Render and Neon, with runs started from GitHub Actions | None new: 1 to 7, live | |
| 10. Schema drift detection | `milestone-10` | Field observations and a drift report | None new | |
| 11. Reconciliation | `milestone-11` | A dry-run comparison of the supplier and the catalog | None new | |
| 12. Observability | `milestone-12` | Metrics, and alert rules with tests | 8, through metrics | |
| 13. Hardening and documentation | `milestone-13` | Retention, load and fuzz tests, the runbook, ADRs | None new | |
| 14. CarRental pull sync | `milestone-14` | CarRental follows the change log | None new | |
| 15. Push path | `milestone-15` | Changes relayed through the webhook delivery service | None new | |
| 16. Three-service demo | `milestone-16` | One script that runs the three services together | None new | |

## Milestone 0: Go refresh and skeleton

**Goal.** A repository where every later milestone can start with a failing test: a Go module, a
local PostgreSQL, and CI that runs the race detector, the linters and a vulnerability check on every
change.

**What was built.**

- An `ingestd` command with `version` and `help`, and a test.
- A Makefile: `make check` runs what CI runs; `make db-up` starts PostgreSQL 18 on port 5434.
- golangci-lint with a pinned release, and govulncheck pinned in `go.mod` as a tool.
- CI with three jobs (tests, lint, vulnerabilities), actions pinned by commit, and Dependabot.

**Experiments.** Written when the gate passes.

**Lesson.** Written when the gate passes.
