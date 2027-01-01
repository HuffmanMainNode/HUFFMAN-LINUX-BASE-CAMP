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
cargo run -- task init tasks/research-task.toml
cargo run -- task inspect tasks/research-task.toml
```

The init commands refuse to overwrite existing files. They create descriptive TOML starter configurations only. Inspect parses the supported Rusty TOML subset and validates required sections, known fields, value types, bounded resource budgets, deny-by-default security settings and relative-path scope. It rejects duplicate keys, unknown fields, malformed values, unsafe path traversal, network enablement and privilege enablement. These checks validate configuration; they do not grant execution authority.

## Supported configuration syntax

Rusty currently accepts:
- Single-level tables such as `[identity]` and `[scope]`.
- The swarm member array table `[[members]]`.
- Double-quoted strings with basic quote/backslash escaping.
- Booleans, unsigned integers and arrays of strings.
- Full-line and inline comments outside quoted strings.

It intentionally rejects unsupported TOML constructs such as dotted/nested tables, inline tables, floats, dates/times, multiline strings and trailing array commas. This is a strict project-specific subset, not a claim of full TOML 1.0 compatibility. Configurations are capped at 1 MiB and must be regular UTF-8 files. Inspection does not execute content.

## Agent identity

Agent profiles define identity, role, purpose, candidate tools, network and filesystem scope, privilege, approval requirements and resource limits. The starter profile has no tools, no network, workspace-only filesystem scope, no privilege and approval required. Editing a profile does not grant runtime authority.

## Swarm composition

A swarm file describes a small operator-owned team: member profile paths, roles, workspace boundary, maximum agent count, parallel task budget and governance defaults. The validator bounds the team size, checks member paths, disables network access, agent spawning, shared secrets and agent-to-agent permissions, and requires human approval.

## Task contracts

Task contracts define one objective, allowed paths, denied paths, authorized targets, tools, runtime/output budgets, approval requirements, acceptance checks and deliverables. Allowed paths must remain within the declared workspace and cannot traverse parent directories. They are a record of intended scope, not an execution grant. A future runtime must reject contracts that exceed operator policy.

## Runtime status

This is a design and configuration scaffold, not a running multi-agent system. Runtime orchestration is gated on full TOML compatibility or a maintained parser, versioned schemas/migrations, task-contract enforcement, sandboxing, capability mediation, cancellation, resource budgets, auditable handoffs and adversarial tests.

## Provider independence

Rusty does not require ChatGPT or any single AI provider. Provider integrations are not currently shipped. Future model adapters must be optional, user-configured, disclose data flows and costs, and operate behind the same capability policy.

See [Agent communication and team composition](AGENT-COMMUNICATION.md) for the proposed message envelope, team roles, continuity and runtime acceptance gates.
