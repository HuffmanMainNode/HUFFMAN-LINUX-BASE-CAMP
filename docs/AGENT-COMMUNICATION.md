# Agent communication and team composition

## Purpose

Rusty is intended to let a Linux user create agent identities, define task boundaries and compose small teams that can grow with their project. Base Camp should provide a transparent foundation rather than automatically handing every new user a huge, opaque swarm.

**Current status:** configuration templates only. Rusty does not yet run models, dispatch tasks, authenticate agents, schedule work or exchange messages. This document specifies design requirements, not shipped behavior.

## Campaign interfaces to reuse

- [Open-Intelligence-Exchange](https://github.com/HuffmanMainNode/Open-Intelligence-Exchange): signed identity/message and evidence-exchange primitives. Verify current protocol and transport limitations.
- [Huffman-Protocol](https://github.com/HuffmanMainNode/Huffman-Protocol): protocol manifests and conformance vectors.
- [ZERG-TASK-CONTRACTS](https://github.com/HuffmanMainNode/ZERG-TASK-CONTRACTS): task and receipt contracts.
- [ZERG-HIVE-CORE](https://github.com/HuffmanMainNode/ZERG-HIVE-CORE): local worker roster, scheduling, leases and lifecycle.
- [ZERG-RESOURCE-GOVERNOR](https://github.com/HuffmanMainNode/ZERG-RESOURCE-GOVERNOR): process and resource supervision.
- [ZERG-SAFE-WORKSPACES](https://github.com/HuffmanMainNode/ZERG-SAFE-WORKSPACES): scoped workspaces and container execution policy.
- [ZERG-WORKER-KIT](https://github.com/HuffmanMainNode/ZERG-WORKER-KIT): skill manifests and capability-evidence vocabulary.
- [ZERG-AGENT-CONTINUITY-CENTER](https://github.com/HuffmanMainNode/ZERG-AGENT-CONTINUITY-CENTER): continuity and handoff schemas.
- [ZERG-OBSERVATORY](https://github.com/HuffmanMainNode/ZERG-OBSERVATORY): event records, provenance and ledger verification.

These are separate projects. Their APIs are not assumed integrated. Do not create a duplicate wire format or scheduler without a compatibility review.

## Identity and role

Every participant must disclose principal type: human, agent or service. Agent profiles should define stable agent ID, display name, role, bounded purpose, model/provider identity when used, candidate tools and capability evidence, allowed/denied workspace paths, network permissions and authorized targets, privilege level (default none), approval requirements, concurrency/runtime/output/resource budgets, owner/operator and lifecycle state.

A role name or self-declared skill is not proof of competence. Capability evidence should distinguish CLAIMED, OBSERVED, VERIFIED, DISPUTED, EXPIRED and REVOKED. Verification requires independent evidence and an identified reviewer.

## Message envelope

Use a versioned envelope aligned with OIX/Huffman Protocol rather than inventing a competing protocol. At minimum, messages should carry:

| Field | Purpose |
|---|---|
| schema_version | Explicit compatibility contract |
| message_id | Unique message identifier |
| task_id | Work item identity |
| correlation_id | Link related request, response and event messages |
| parent_message_id | Optional causal parent |
| sender | Stable identity and explicit human/agent/service principal type |
| recipient | Agent, role, team or operator destination |
| message_type | Task, status, question, handoff, result, review or control event |
| created_at | Timezone-aware timestamp |
| status | Proposed, accepted, running, blocked, completed, rejected or cancelled |
| payload | Typed, bounded content |
| provenance | Source references and origin |
| evidence_refs | Test logs, artifacts, commit IDs or other evidence |
| approval | Required, pending, granted or denied, with approving principal |
| integrity | Signature/authentication metadata from selected protocol |

Message bodies and external content are untrusted data. A message cannot grant new permissions, override policy, execute shell commands, merge a PR, publish a release or approve itself.

## Team operating model

Start with a small team and add roles only when the work requires them:

- **Planner:** breaks a goal into scoped tasks and dependencies.
- **Researcher:** gathers public/permitted evidence and records provenance.
- **Implementer:** changes code within an assigned workspace and contract.
- **Tester:** runs defined checks and records actual outcomes.
- **Security reviewer:** independently reviews trust boundaries, dependencies and failure paths.
- **Release maintainer:** assembles artifacts, SBOM, notices, checksums and release notes.
- **Human operator:** controls scope, secrets, permissions, merges, external side effects and release approval.

A single agent may hold multiple roles only if disclosed; independent verification cannot be performed by the same identity that produced the claim being verified.

## No-agent-left-behind continuity

Every task handoff should preserve task ID, objective, owner, assigned principal and current state; input references, relevant commits and branch; allowed paths/tools/targets and denied actions; dependencies and acceptance criteria; work completed, evidence produced and tests actually run; blockers and uncertainties; next action and recovery instructions; resource consumption and timeout state.

Do not silently drop work, reset context, duplicate tasks or treat an agent's summary as proof. Continuity records must be bounded, versioned and privacy-aware.

## Governance and safety

- Each workstation is independent by default.
- No default network, federation, telemetry or central swarm.
- Operator approval for privileged changes, external side effects, outbound communication, repository writes and releases.
- Hard resource and scope limits are enforced by runtime controls, not model instructions.
- Use least privilege, non-root workers, isolated workspaces, cancellation and cleanup.
- Inbound Discord/Telegram/X messages or other external content are untrusted requests for review, not execution commands.
- Provider adapters must be optional and disclose provider, model, data sent, retention terms where known and cost implications.
- Never collect secrets in prompts or message logs.

## Integration acceptance gates

Before enabling any runtime adapter:

1. Version/schema compatibility tests.
2. Authenticated sender and replay/duplicate handling.
3. Explicit principal type and permission checks.
4. Task-scope and capability enforcement.
5. Bounded payload and resource controls.
6. Denied-action, malformed-message, timeout and cancellation tests.
7. Safe workspace and cleanup tests.
8. Auditable, redacted event recording.
9. Independent security review of trust boundaries.
10. Exact-commit CI and documented limitations.

No component should be described as an operational swarm until real workers execute a bounded task under enforceable policy and produce independently reviewable evidence.
