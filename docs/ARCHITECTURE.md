# Architecture

Base Camp is a local-first Linux workstation composed of independently reviewable layers:

1. Distribution packages provide the host toolchain and selected utilities.
2. Rusty is the Rust CLI and intended future control plane.
3. Agent identity profiles describe roles, purpose, candidate tools and boundaries.
4. Swarm composition files describe team membership, governance and resource budgets.
5. Task contracts describe one bounded objective, scope, tools, approval and acceptance criteria.
6. Future capability adapters mediate tools and external services under explicit policy.
7. Future execution services provide scheduling, isolated workspaces, resource control, event logging and optional communication.

## Implemented now

- Ubuntu/Debian apt installer with rookie, developer, security, research and full profiles.
- Curated package, tool-family and public HuffmanMainNode ecosystem manifests.
- Rusty commands for help/version/profile list and init/inspect of agent identity, swarm composition and task contract templates.\n- Strict validation of Rusty's supported TOML subset: duplicate/unknown field rejection, type checks, required fields, bounded execution budgets, deny-by-default network/privilege/approval settings, and relative-path traversal checks.
- Refusal to overwrite existing Rusty template files.
- Linux CI for Rust formatting/tests, CLI flows, local package installation, installer tests and JSON manifest validation.

## Not implemented yet

Rusty does not execute tasks, schedule agents, call model providers, run sandboxed workers, open network connections, or communicate with other agents. Template inspection parses only the documented Rusty TOML subset, not all TOML 1.0 features. It rejects duplicate and unknown fields, malformed values, unsafe relative paths, and unsafe network/privilege/approval settings. It is not a full TOML implementation or a security boundary; it does not enforce OS-level access controls. The ecosystem registry is reference-only and does not clone, build, import or execute listed repositories.

## Future execution architecture

The future runtime should be split into narrow services:

- **Schema and policy layer:** full TOML 1.0 parsing, versioned schemas/migrations, reject unknown or over-broad fields; resolve operator policy before accepting task intent.
- **Identity and capability layer:** distinguish human, agent and service principals; authenticate identities; bind capabilities to a specific task, workspace and expiry.
- **Task and scheduler layer:** validated contracts, dependency graph, idempotency, leases, fair queueing, retries, cancellation and recovery.
- **Workspace and execution layer:** isolated project workspaces, non-root workers, explicit mounts, no network by default, enforceable resource ceilings and cleanup.
- **Communication layer:** versioned messages, authenticated sender, replay controls, correlation IDs, bounded payloads and explicit approval state.
- **Observability layer:** append-only events, redaction, provenance, evidence references and export controls.
- **Provider adapter layer:** optional user-configured local or remote model providers; explicit disclosure of what context leaves the machine, provider identity and potential cost.

## Reuse existing campaign components

Before implementing a new subsystem, inspect current contracts and licenses in ZERG-TASK-CONTRACTS, ZERG-HIVE-CORE, ZERG-RESOURCE-GOVERNOR, ZERG-SAFE-WORKSPACES, ZERG-WORKER-KIT, ZERG-AGENT-CONTINUITY-CENTER, ZERG-OBSERVATORY, Open-Intelligence-Exchange and Huffman-Protocol. Integrate through versioned adapters only after compatibility and security review. Do not duplicate a protocol or claim integration before code and tests demonstrate it.

See [Ecosystem map](ECOSYSTEM-MAP.md), [Rusty](RUSTY.md), [Agent communication](AGENT-COMMUNICATION.md) and [Security model](SECURITY-MODEL.md).
