# Roadmap

## Implemented foundation

- Ubuntu/Debian apt installer with rookie, developer, security, research and full package profiles plus dry-run.
- Curated package profiles, tool-family catalogue and public HuffmanMainNode ecosystem registry.
- Rusty Rust CLI with help/version/profile listing.
- Rusty agent identity, swarm composition and task contract init/inspect commands.\n- Rusty strict validation for its supported TOML subset, including duplicate/unknown-key rejection, type checks, bounded budgets, deny-by-default network/privilege/approval settings, safe relative paths and workspace containment.
- Rusty template creation refuses to overwrite existing files.
- Agent/team/task configuration templates default to no network, no privilege, explicit human approval, bounded resource settings and no automatic agent spawning.
- Linux CI for formatting, Rust unit tests, CLI integration tests, local install verification, installer syntax/profile tests and JSON manifest validation.
- Campaign-wide AI agent guidance and repository navigation files in the master portfolio and core repositories.

## Next engineering gates

1. **Configuration compatibility:** extend the strict project-specific TOML subset to full TOML 1.0 compatibility using a maintained parser; add versioned schemas, semantic migrations and cross-version fixtures.
2. **Task policy engine:** explicit allowlists, deny rules, authorization scope, capability grants and approval state.
3. **Local task runtime:** durable task state, idempotency, dependency graph, cancellation, retry policy and crash recovery.
4. **Worker isolation:** non-root process execution, scoped filesystem, no-network default, resource ceilings, timeout and reliable cleanup.
5. **Agent communication:** authenticated principal identity, versioned envelopes, correlation/replay controls, bounded messages and safe inbound review.
6. **Existing system adapters:** compatibility-tested integration with ZERG task contracts, Hive, resource governor, safe workspaces, worker kit, continuity center, Observatory, OIX and Huffman Protocol.
7. **User-defined agent teams:** role/skill authoring, team templates, operator-controlled composition, transparent agent lifecycle, cooldown, fair scheduling and review workflows.
8. **Model adapters:** provider-independent interface, optional local/remote providers, user-controlled configuration, explicit context/data-flow disclosure and cost reporting. No ChatGPT dependency is required.
9. **Supply chain and release:** license/provenance review, secret scanning, SBOM, reproducible builds, checksums/signatures, release notes and rollback evidence.
10. **Distribution expansion:** clean install, upgrade and rollback on supported Ubuntu/Debian versions; add Fedora/Arch only after dedicated test matrices.

No roadmap item is shipped until implementation, meaningful tests, documentation and exact-commit CI evidence exist. Security claims require separate evidence and review.
