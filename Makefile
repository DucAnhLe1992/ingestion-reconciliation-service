# Run `make` or `make help` for the list of targets.

# Keep in step with the golangci-lint-action version in .github/workflows/ci.yml.
GOLANGCI_LINT_VERSION := v2.16.0

BIN := $(CURDIR)/bin
# The version is in the file name, so changing GOLANGCI_LINT_VERSION downloads the new release.
GOLANGCI_LINT := $(BIN)/golangci-lint-$(GOLANGCI_LINT_VERSION)

.DEFAULT_GOAL := help
.PHONY: help build run test lint vuln toolchain fmt tidy check db-up db-down db-psql clean

help: ## Show this list
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  %-9s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the binaries into bin/
	go build -o $(BIN)/ ./cmd/...

run: ## Run ingestd, with arguments in ARGS, e.g. make run ARGS=version
	go run ./cmd/ingestd $(ARGS)

test: ## Run the tests with the race detector
	go test -race ./...

lint: $(GOLANGCI_LINT) ## Run go vet and golangci-lint
	go vet ./...
	$(GOLANGCI_LINT) run

# govulncheck is pinned in go.mod as a tool; Dependabot updates it (see .github/dependabot.yml).
vuln: ## Check the code and the Go release that builds it for known vulnerabilities
	go tool govulncheck ./...

# Dependabot doesn't move go.mod's toolchain line; CI's vulnerabilities job warns when it is behind.
toolchain: ## Move go.mod to the newest patch release of its Go version
	go get toolchain@patch

fmt: $(GOLANGCI_LINT) ## Format the code (gofmt and goimports)
	$(GOLANGCI_LINT) fmt

tidy: ## Fail if go.mod or go.sum is not tidy
	go mod tidy -diff

check: tidy lint vuln test build ## Everything CI checks

db-up: ## Start PostgreSQL on 127.0.0.1:5434 and wait until it is ready
	docker compose up -d --wait

db-down: ## Stop PostgreSQL, keeping its data (docker compose down -v drops it)
	docker compose down

db-psql: ## Open psql in the database container
	docker compose exec db psql -U ingestd -d ingestd

clean: ## Remove bin/, including the downloaded golangci-lint
	rm -rf $(BIN)

# The official installer downloads the release binary and checks its checksum. A binary built
# with `go install` would use your local Go, which may be older than the code it must analyse.
$(GOLANGCI_LINT):
	@mkdir -p $(BIN)
	curl -sSfL https://golangci-lint.run/install.sh | sh -s -- -b $(BIN) $(GOLANGCI_LINT_VERSION)
	@mv $(BIN)/golangci-lint $@
