# HUFFMAN LINUX BASE CAMP

**Independent Linux engineering workstation by HuffmanMainNode.**

Base Camp is a local-first Linux terminal environment. Its Rust control plane, **Rusty**, is designed to grow from a safe single-user tool into a user-composed development and agent workbench. Users choose capabilities, define agent identities and task contracts, and assemble small swarms deliberately.

## Current engineering status

This repository is an early, tested foundation—not yet a complete workstation distribution. The current installer targets Ubuntu/Debian-family systems and provides package profiles, dry-run planning, and explicit installation. Rusty’s executable orchestration runtime, agent sandboxing, tool adapters, and swarm scheduler are planned engineering milestones, not shipped features. Do not mistake the roadmap for implemented functionality.

## Quick start

```bash
git clone https://github.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP.git
cd HUFFMAN-LINUX-BASE-CAMP
bash install.sh --profile rookie --dry-run
```

Review the package plan, then run `bash install.sh --profile rookie` to install. The installer uses the distribution package manager and asks before changing the system. It does not fetch and execute remote scripts.

## Profiles

| Profile | Purpose |
|---|---|
| rookie | Git, Python, shell basics and guided first steps |
| developer | Compilers, build tools, GitHub CLI and quality tooling |
| security | Defensive auditing, secret scanning and SBOM utilities |
| research | Data handling and passive OSINT workflow |
| full | Combined supported package groups; review before installing |

Package availability varies by distribution. Unavailable packages are reported rather than silently adding third-party repositories.

## Rusty design

Rusty is intended as a local control plane, not a hosted agent service. The planned architecture separates:

- **Identity:** user-authored agent name, role, purpose, capabilities and boundaries.
- **Task contracts:** objective, inputs, allowed tools, scope, outputs, deadlines and acceptance tests.
- **Execution adapters:** explicit, locally configured tools; no hidden remote shell.
- **Orchestration:** small user-defined teams, queues, handoffs, review gates and resource budgets.
- **Observability:** local event logs with redaction and retention controls.
- **Policy:** deny-by-default permissions, per-action approval and auditable decisions.

No default swarm membership, telemetry, listening service, background upload, credential harvesting, or remote control. Agents do not gain permissions merely by being created. External AI providers are optional adapters and are not bundled as a dependency; provider data flows and costs must be disclosed before activation.

## Public HuffmanMainNode ecosystem

These are separately maintained public projects. Base Camp links to them as source projects; it does not silently vendor, execute, or trust their code.

- [HUFFMANMAINNODE-2027](https://github.com/HuffmanMainNode/HUFFMANMAINNODE-2027)
- [REVERSE-ENGINEER-EVERYTHING](https://github.com/HuffmanMainNode/REVERSE-ENGINEER-EVERYTHING)
- [OPEN-RESEARCH-GRID](https://github.com/HuffmanMainNode/OPEN-RESEARCH-GRID)
- [REVERSE-ENGINEERING-TARGETS](https://github.com/HuffmanMainNode/REVERSE-ENGINEERING-TARGETS)
- [OPEN-DISTRIBUTED-AGENT-FABRIC](https://github.com/HuffmanMainNode/OPEN-DISTRIBUTED-AGENT-FABRIC)
- [ZERG-HIVE-CORE](https://github.com/HuffmanMainNode/ZERG-HIVE-CORE)
- [ZERG-TASK-CONTRACTS](https://github.com/HuffmanMainNode/ZERG-TASK-CONTRACTS)
- [ZERG-RESOURCE-GOVERNOR](https://github.com/HuffmanMainNode/ZERG-RESOURCE-GOVERNOR)
- [ZERG-OBSERVATORY](https://github.com/HuffmanMainNode/ZERG-OBSERVATORY)
- [Huffman-Reverse-Intelligence](https://github.com/HuffmanMainNode/Huffman-Reverse-Intelligence)

Each source repository must pass an independent license, dependency, secret, provenance and security review before an adapter or component is enabled. Private repositories are never queried or included.

## Security boundaries

- Passive public-source research by default; active testing requires explicit authorization and scope.
- No credential theft, phishing, malware deployment, persistence, evasion, destructive actions or unauthorized access workflows.
- No root-running agents. Privileged package installation is a separate operator-confirmed step.
- No default network listener or inter-installation communication.
- Containers are not represented as equivalent to hardened virtual machines.

## Documentation

See [Installation](docs/INSTALLATION.md), [Architecture](docs/ARCHITECTURE.md), [Security model](docs/SECURITY-MODEL.md), [Tool catalog](docs/TOOL-CATALOG.md), [Rookie guide](docs/ROOKIE-GUIDE.md), [Expert guide](docs/EXPERT-GUIDE.md), [Roadmap](ROADMAP.md), [Contributing](CONTRIBUTING.md), and [Security reporting](SECURITY.md).

## Release standard

A passing local test is not a penetration test or independent audit. No military-grade, state-level, or certification claim is made. Public releases require clean-install and upgrade/rollback tests, dependency and license review, secret scanning, SBOM generation, reproducible build evidence, and documented threat-model review.

## License

Apache-2.0. See [LICENSE](LICENSE).
