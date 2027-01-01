# Rusty

Rusty is the Rust-based local command-line foundation for Base Camp.

## Implemented commands

```bash
cargo run -- version
cargo run -- profile list
cargo run -- agent init agents/researcher.toml
cargo run -- agent inspect agents/researcher.toml
cargo run -- swarm init teams/local-team.toml
cargo run -- swarm inspect teams/local-team.toml
```

The init commands refuse to overwrite existing files. They create descriptive TOML starter configurations only. Inspect performs basic required-section and safety-field text checks; it is not a strict TOML parser. These commands do not launch agents, schedule work, invoke models, or open network connections.

## Swarm composition

A swarm file describes a small operator-owned team: member profile paths, roles, a workspace boundary, maximum agent count, parallel task budget, and governance defaults. The initial template disables network access, agent spawning, shared secrets and agent-to-agent permissions. Human approval is required.

This is a design scaffold, not a running multi-agent system. Runtime orchestration is gated on schema validation, task contracts, sandboxing, capability mediation, cancellation, resource budgets and audit tests.

## Trust and provider independence

Rusty does not require ChatGPT or any single AI provider. Provider integrations are not currently shipped. Future model adapters must be optional, user-configured, disclose data flows and costs, and operate behind the same capability policy.
