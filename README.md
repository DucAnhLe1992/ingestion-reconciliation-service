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

## Guarantees

These are the targets. Each will link to the test that proves it once its milestone is done.

| Guarantee | Milestone | Proven by |
|---|---|---|
| An interrupted run resumes from its last checkpoint with no lost or duplicated records. | M4 | Not yet |
| A failed or partial run never changes the live catalog. | M3 | Not yet |
| Every rejected record is stored with a reason code. | M6 | Not yet |
| Records deleted upstream are marked deleted (tombstoned) after a complete run, never hard-deleted. | M7 | Not yet |
| At most one run per source is active at any time. | M2, M5 | Not yet |
| Data age and last successful run are always observable. | M10, M11 | Not yet |

What it does not promise:

- **Not real-time.** Freshness is bounded by the schedule interval plus the run's duration.
- **No exactly-once delivery** to downstream consumers. Readers query the catalog.
- **Incremental mode can miss changes** if the upstream sets `updated_at` incorrectly. A periodic
  full run corrects this.

## Quick start

You need Go 1.21 or later, Docker and Make. `go.mod` asks for Go 1.27.5, and an older `go` command
downloads that toolchain by itself the first time it runs here.

```bash
make check                # what CI checks: tidy modules, go vet, golangci-lint, tests with -race, build
make run ARGS=version     # run ingestd
make db-up                # PostgreSQL 18 on 127.0.0.1:5434, for the milestones that need it
```

`make` alone lists every target. The first `make lint` downloads the pinned golangci-lint release
into `bin/`, so nothing is installed globally.

The local database is `postgres://ingestd:ingestd@127.0.0.1:5434/ingestd?sslmode=disable`. Port
5434 leaves 5433 to the webhook delivery service, so both can run at once.

## Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every push to `main` and every pull
request: one job checks that the modules are tidy, then runs `go vet`, the tests with the race
detector and the build; another runs golangci-lint with [`.golangci.yml`](.golangci.yml). Actions
are pinned by commit, and Dependabot proposes updates weekly.

## Repository layout

Directories appear with the milestone that first puts code in them.

```text
cmd/
  ingestd/          the service and its CLI subcommands (M0)
  fakesource/       a fake supplier API that misbehaves on demand (M1)
internal/
  config/           settings from environment variables
  db/               connection pool, migrations and sqlc queries (M2)
  source/           the upstream client: paging, retries, error classes (M3)
  ingest/           runs, checkpoints and staging (M3, M4)
  publish/          merging a finished run into the catalog (M3)
  validate/         record validation and reason codes (M6)
  drift/            schema observations (M8)
  reconcile/        source versus catalog reports (M9)
  api/              the HTTP API (M10)
  metrics/          Prometheus metrics (M11)
test/e2e/           whole-system tests against the fake source
docs/               ADRs, the runbook and the guarantees
```

`internal/` packages depend on interfaces they define themselves; `cmd/` wires the concrete types
together.
