# Roadmap

## Shipped foundation

- Ubuntu/Debian apt installer with five package profiles and dry-run.
- Rusty CLI crate with help/version/profile listing and agent profile init/inspect.
- Baseline privacy and safety documentation.
- Linux CI definition for Rust formatting, tests and installer checks.

## Next gates

1. Add strict TOML parsing and versioned agent/task schemas.
2. Add a swarm composition manifest and validation without execution.
3. Build local task queue, cancellation and resource accounting.
4. Add capability broker and sandbox adapter; deny by default.
5. Add local audit events, redaction and retention controls.
6. Add reviewed adapters for public HuffmanMainNode projects.
7. Add SBOM, license/provenance checks, secret scanning and signed release artifacts.
8. Add distro-specific clean install, upgrade and rollback testing.

No roadmap item is considered shipped until code, tests, documentation and CI evidence exist.
