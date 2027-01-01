# Rusty

Rusty is the Rust-based local control-plane foundation for Base Camp.

## What ships now

The first CLI provides:
- version and help output;
- a list of Base Camp installer profiles;
- creation of a non-executable agent identity template;
- basic inspection of required template sections and baseline safety fields.

It does **not** schedule agents, run arbitrary tools, create a swarm, call an AI provider, or open network listeners. Those capabilities must not be advertised as implemented.

## Agent identity model

An identity file is descriptive configuration, not executable authority. A future runtime must separately validate a signed/approved task contract, resolve capabilities against a local allowlist, enforce resource limits, isolate execution, record an auditable event trail, and require approval for sensitive actions.

The starter profile defaults to no tools, no network, workspace-only filesystem scope, no privilege, and approval required. Editing text in an identity file must never silently grant a capability.

## Planned runtime gates

1. Strict TOML schema validation and versioned migrations.
2. Task-contract engine with explicit scope and acceptance criteria.
3. Capability broker with deny-by-default policy.
4. OS-level sandbox integration and resource limits.
5. Local event log with secret redaction and retention controls.
6. Human review and handoff protocol.
7. Optional model-provider adapters with explicit disclosure and opt-in.
8. Multi-agent scheduling only after isolation, cancellation, budget and audit tests pass.

No remote control plane or cross-installation network is part of the default architecture.
