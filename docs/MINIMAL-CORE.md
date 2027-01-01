# Rusty Minimal Core

## Objective

Keep the terminal control tool usable on modest Linux hardware. Rusty must remain a small, local-first CLI. Optional workstation packages and future agent-runtime components must not become mandatory dependencies of the core.

## Current verified boundary

The current Rusty CLI generates and inspects local agent, swarm and task configuration. It does not execute tasks, schedule agents, invoke model providers, launch workers or open network listeners. Do not describe it as a running agent team.

The package installer is separate from the CLI. The `rookie`, `developer`, `security`, `research` and `full` profiles install different package sets; the larger profiles are not representative of Rusty's own footprint.

## Minimal-core requirements

- Keep the Rust CLI free of unnecessary runtime dependencies.
- Preserve local-only operation and no background service by default.
- Keep model providers, container engines, security utilities and research tools optional.
- Provide a standalone release binary for supported Linux targets.
- Document dynamic library requirements and minimum supported OS versions.
- Avoid network access unless an explicit future command requires it and the operator approves.
- Keep configuration validation distinct from enforcement and OS-level isolation.
- Maintain Linux and Windows CI; do not add macOS runners unless project policy is explicitly changed.

## Acceptance gates

1. Build a release binary on each declared Linux target.
2. Run CLI smoke tests from a clean environment without Python or container tooling installed.
3. Verify help, version, profile listing, template creation and inspection.
4. Confirm no daemon, listener, telemetry or outbound connection is started by basic commands.
5. Record binary size and dependency linkage.
6. Measure cold-start latency and peak resident memory on documented hardware.
7. Keep benchmark commands, raw results, hardware details and commit SHA in the evidence record.
8. Verify that optional package profiles do not leak dependencies into the minimal CLI install path.

## Non-goals

This milestone does not promise a complete agent runtime, universal Linux distribution support, hardened sandboxing, or fixed RAM/CPU numbers. Those require separate implementations and evidence.

## Next work

See [Resource Benchmarks](RESOURCE-BENCHMARKS.md) for the measurement protocol and [Roadmap](../ROADMAP.md) for the broader execution gates.
