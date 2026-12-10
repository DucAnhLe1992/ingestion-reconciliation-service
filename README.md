# Ingestion and Reconciliation Service

[![CI](https://github.com/DucAnhLe1992/ingestion-reconciliation-service/actions/workflows/ci.yml/badge.svg)](https://github.com/DucAnhLe1992/ingestion-reconciliation-service/actions/workflows/ci.yml)

`ingestd` imports a vehicle fleet feed from an unreliable supplier API into PostgreSQL. It keeps a
trustworthy local copy, explains every record it rejected, detects deletions and schema drift, and
reports how fresh and how correct the data is.

It is the second service in a portfolio with the
[webhook delivery service](https://github.com/DucAnhLe1992/webhook-delivery-service) and
[CarRental](https://github.com/DucAnhLe1992/CarRental): ingestd is to become the trusted path from
a vehicle supplier to CarRental's cars.

**Status:** milestone 0, the repository skeleton. Nothing is imported yet.

**How it is built:** one milestone at a time, with GitHub Copilot as a pair programmer, so the
commits it helped with name it as co-author. [How it was built](docs/MILESTONES.md) records each
milestone as it is finished: what it added, and the experiments that broke it.

## Guarantees

These are the targets. Each will link to the test that proves it, in `docs/guarantees.md`, once its
milestone passes.

| # | Guarantee | Milestone | Proven by |
|---|---|---|---|
| 1 | A failed or partial run never changes the live catalog. | M3 | Not yet |
| 2 | An interrupted run resumes with no lost or duplicated records. | M4 | Not yet |
| 3 | A run has one owner: a paused worker that wakes up cannot write. | M4 | Not yet |
| 4 | At most one run per source is active. | M2, M5 | Not yet |
| 5 | Every rejected record is stored with a reason and its raw bytes, and never deletes or replaces the last good version. | M6 | Not yet |
| 6 | Records gone upstream are tombstoned only after a complete full run, and never in bulk without an operator. | M7 | Not yet |
| 7 | Every catalog change has exactly one change-log row, with a version, readable in commit order. | M3, M7 | Not yet |
| 8 | Data age and the last successful run are always observable. | M8, M12 | Not yet |

What it does not promise:

- **Not real-time.** Freshness is bounded by the schedule interval plus the run's duration.
- **Deletions are found only by full runs,** so a deletion can be as old as the last full run. The
  API reports that age separately.
- **At least once.** Changes are delivered at least once; consumers apply them by version.
- **Incremental mode can miss a change** if the supplier sets `updated_at` wrongly. A periodic full
  run corrects it.
- **No schedule on the free deployment.** Nothing is scheduled inside the service there, and the
  freshness target applies to the local setup only.

## Quick start

You need Go 1.21 or later, Docker and Make. `go.mod` asks for Go 1.27.5, and an older `go` command
downloads that toolchain by itself the first time it runs here.

```bash
make check                # what CI checks: tidy modules, go vet, golangci-lint, govulncheck, tests with -race, build
make run ARGS=version     # run ingestd
make db-up                # PostgreSQL 18 on 127.0.0.1:5434, for the milestones that need it
```

`make` alone lists every target. The first `make lint` downloads the pinned golangci-lint release
into `bin/`, so nothing is installed globally.

The local database is `postgres://ingestd:ingestd@127.0.0.1:5434/ingestd?sslmode=disable`. Port
5434 leaves 5433 to the webhook delivery service, so both can run at once.

## Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every push to `main` and every pull
request, in three jobs:

- one checks that the modules are tidy, then runs `go vet`, the tests with the race detector and
  the build;
- one runs golangci-lint with [`.golangci.yml`](.golangci.yml);
- one runs govulncheck, which checks the code and the Go release that builds it.

govulncheck is pinned in `go.mod` as a tool. Actions are pinned by commit, and Dependabot proposes
updates weekly. Dependabot doesn't move the `toolchain` line in `go.mod`, so the vulnerabilities job
warns when a newer Go patch release is out, and `make toolchain` moves to it.

## Repository layout

Directories appear with the milestone that first puts code in them.

```text
cmd/
  ingestd/              the service and its CLI subcommands (M0)
  fakesource/           a thin main around internal/fakesource (M1)
internal/
  config/               settings from environment variables
  db/                   pool, connection limits, error classes, migrations, sqlc queries (M2, M3)
  testdb/               a database per test, copied from a migrated template (M2)
  fakesource/           a fake supplier that misbehaves on demand, with its own clock (M1)
    testdata/cars.json  CarRental's seed cars, embedded in the binary (M1)
  source/               the supplier client: paging, retries, guards (M3)
  ingest/               run lifecycle, leases, page transactions, the runner (M3, M4)
  publish/              merging a finished run into the catalog, and the change log (M3)
  validate/             record validation and reason codes (M6)
  drift/                schema observations (M10)
  reconcile/            supplier versus catalog reports (M11)
  relay/                pushing changes through the webhook delivery service (M15)
  api/                  the HTTP API (M8)
  metrics/              Prometheus metrics (M12)
test/e2e/               subprocess kill and pause tests (M4)
docs/
  MILESTONES.md         how it was built, one milestone at a time
  guarantees.md         each guarantee and the test that proves it (from M2)
  adr/                  architecture decision records
  events/               the change schema and fixtures: the contract with consumers (M6, M8)
  runbook.md            what to do when an alert fires (M13)
```

`internal/` packages depend on interfaces they define themselves; `cmd/` wires the concrete types
together.
