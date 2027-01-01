# Public ecosystem integration map

This map connects Base Camp to the public HuffmanMainNode engineering portfolio. It is an architecture and navigation map, not a claim that these repositories are already linked at runtime. Every project remains independently installable and independently governed.

## Intended local workflow

```text
Linux operator
  |
  +-- Base Camp installer and tool profiles
  |
  +-- Rusty (local configuration and future control plane)
        |
        +-- Agent identity profiles
        +-- Swarm composition manifests
        +-- Task contracts and acceptance checks
        |
        +-- Future reviewed adapters (not yet shipped)
              |
              +-- ZERG-TASK-CONTRACTS: contract schema and validation
              +-- ZERG-HIVE-CORE: local worker roster and task scheduling
              +-- ZERG-RESOURCE-GOVERNOR: process/resource supervision
              +-- ZERG-SAFE-WORKSPACES: scoped workspaces and container policy
              +-- ZERG-WORKER-KIT: worker skill and capability evidence
              +-- ZERG-OBSERVATORY: append-only event ledger and verification
              +-- Open-Intelligence-Exchange: signed identity/message primitives
              +-- Huffman-Defensive-Intelligence: local evidence normalization
              +-- OPEN-RESEARCH-GRID: research registry and dossier workflow
              +-- REVERSE-ENGINEERING-TARGETS: authorized target registry
              +-- Huffman-Reverse-Intelligence: future analysis workbench
```

## Integration order

1. **Contract compatibility:** map Rusty task fields to ZERG-TASK-CONTRACTS schemas; reject unknown or over-broad fields.
2. **Worker governance:** connect worker identity and capability declarations to ZERG-WORKER-KIT evidence. A declared skill is not proof of competence.
3. **Scheduling:** use ZERG-HIVE-CORE only after task contracts and worker states are validated.
4. **Execution boundaries:** use ZERG-RESOURCE-GOVERNOR and ZERG-SAFE-WORKSPACES for resource and workspace controls. Their documented platform limitations must remain visible.
5. **Audit trail:** emit redacted events to ZERG-OBSERVATORY and verify ledger integrity.
6. **Identity and communication:** review Open-Intelligence-Exchange and HDI adapters separately. Inbound messages are untrusted; they cannot approve or execute tasks.
7. **Research and reverse engineering:** link the research and target registries as read-only project workspaces until licensing, provenance and scope checks pass.

## Trust and dependency rules

- The registry at [manifests/ecosystem.json](../manifests/ecosystem.json) is reference-only.
- No repository is auto-cloned, built, imported, or executed.
- No private repository, issue, artifact, token, or credential is included.
- Each repository must pass a source, license, dependency, provenance, secret, and security review before a code adapter is enabled.
- OPEN-DISTRIBUTED-AGENT-FABRIC has architecture documentation but no runtime and no selected OSI-approved license; it is not a dependency.
- ZERG components are local foundations, not a complete federated swarm. Their interfaces must be checked at exact commits before integration.
- Base Camp must not silently create network links between installations. Any future transport is opt-in, scoped, authenticated, logged, and independently disableable.

## Current implementation boundary

Shipped Rusty commands create and inspect local agent, swarm, and task templates. They do not yet invoke these repositories, start workers, call model providers, schedule tasks, or communicate across nodes. The next milestone is strict schema compatibility and adapter contracts—not a one-shot monolithic swarm.
