# Go + Nix Demo

Show how to use a single `flake.nix` for DevShell, run, build, tests, and CI of a Go web service.

## Requirements
- Nix with Flakes enabled. If needed, run commands with:
  - `--extra-experimental-features "nix-command flakes"`

## Commands (via flake)

- Enter the DevShell (Go + Git):
  ```bash
  nix develop
  # or
  nix develop --extra-experimental-features "nix-command flakes"
  ```
  Note: Go is pinned to the nixpkgs version `go_1_22`.

- Run the application (port 8080):
  ```bash
  nix run .#web
  ```
  This runs the packaged binary from Nix (rebuilds only when sources change).

- Tests:
  ```bash
  nix run .#test
  ```

## Endpoints
- `GET /` → "Hello from Nix + Go!"
- `GET /health` → "ok"

## What the flake provides
- `devShells.default`: development shell with `go_1_22`, `gopls`, and `golangci-lint`.
- `packages`:
  - `web` (default): Nix package built with `buildGoModule` from `cmd/web`.
- `apps`:
  - `test`: `go test ./...` with local Go caches

## CI (GitHub Actions)
Workflow in `.github/workflows/ci.yml`:
- Installs Nix with flakes enabled.
- Builds the Nix package: `nix build .#web`.
- Runs tests: `nix run .#test` (fast, uses Go caches).

## Tips and common issues
- First `buildGoModule` build: you may see a vendor hash mismatch. Replace the suggested hash in `flake.nix` (attribute `vendorHash`) and re-run.
- "missing go.sum entry":
  ```bash
  nix develop -c go mod tidy
  # then commit the go.sum file
  ```
- Update the Go version: edit `flake.nix` and switch `go_1_22` to `go_1_23` (if available in the channel used).
- This project does not use a Makefile or other recipes — only `flake.nix`.

## Relevant structure
- `flake.nix` — DevShell, package, and test app
- `cmd/web/main.go` — HTTP server (chi + zerolog)
- `cmd/web/main_test.go` — Pure logic tests
- `internal/version` — version information injected at build time
