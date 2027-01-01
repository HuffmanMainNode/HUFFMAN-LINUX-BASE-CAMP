# HUFFMAN LINUX BASE CAMP

**Independent Linux engineering workstation by HuffmanMainNode.**

Base Camp is a local-first Linux terminal environment. Its Rust control plane, **Rusty**, is designed to grow from a safe single-user tool into a user-composed development and agent workbench. Users choose capabilities, define agent identities and task contracts, and assemble small swarms deliberately.

## AI-assisted development

AI coding agents should start with [AGENTS.md](AGENTS.md) and [llms.txt](llms.txt). Claude, Gemini and GitHub Copilot entrypoints are also included. The campaign-wide mission and cross-repository architecture map is maintained in [AI-CAMPAIGN-CONTEXT.md](https://github.com/HuffmanMainNode/HUFFMANMAINNODE-2027/blob/main/AI-CAMPAIGN-CONTEXT.md).

## Current engineering status

This repository contains a working Ubuntu/Debian package installer, curated tool manifests, and an early Rusty CLI. Rusty can generate and inspect agent identity and swarm-composition templates. It does **not** yet schedule or execute agents, invoke AI models, provide sandboxed workers, or create live swarm communication. Those are explicit next engineering milestones, not shipped features.

## Quick start

Base Camp is a workstation environment layered on your existing Linux distribution, not a replacement OS image.

```bash
git clone https://github.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP.git
cd HUFFMAN-LINUX-BASE-CAMP
bash get-basecamp.sh --profile rookie --dry-run
bash get-basecamp.sh --profile rookie
```

The bootstrap verifies the source layout and uses the existing apt installer on Ubuntu/Debian. Choose `developer`, `security`, `research`, or `full` after reviewing the package plan. See [Getting Started](docs/GETTING-STARTED.md) for the one-file download path, unpack-only mode, and troubleshooting.

## Rusty commands

The developer and full profiles include the distro Rust toolchain. Then:

```bash
cargo run -- version
cargo run -- profile list
cargo run -- agent init agents/researcher.toml
cargo run -- agent inspect agents/researcher.toml
cargo run -- swarm init teams/local-team.toml
cargo run -- swarm inspect teams/local-team.toml
cargo run -- task init tasks/research-task.toml
cargo run -- task inspect tasks/research-task.toml

# Optional: export the validated Rusty task to the ZERG JSON contract format
# (install ZERG-TASK-CONTRACTS separately; no Python runtime is bundled into Rusty)
zerg-contract import-rusty tasks/research-task.toml --output tasks/research-task.contract.json
```

These commands create and inspect local configuration only. Inspect validates Rusty's supported TOML subset, rejects unknown/duplicate fields, enforces typed fields and bounded budgets, and refuses unsafe path scope. It is configuration validation only; no agents are launched.

## Workstation profiles

| Profile | Main contents |
|---|---|
| rookie | Git, Python, virtual environments and core build tools |
| developer | Rust, C/C++ build/debug, Git, Python, rootless container tooling and Ansible |
| security | Defensive host review, package integrity, malware scanning and packet inspection |
| research | SQLite, JSON, PDF/OCR, metadata, DNS and WHOIS tools |
| full | Combined supported package groups; review the full list before installing |

Package availability varies by distribution. Unavailable packages are reported rather than silently adding third-party repositories. Tools are installed, not automatically configured or run. Installing a tool does not authorize testing a system.

## Agent and swarm design

Rusty provides starter identity and team-composition templates. Users can author names, roles, purposes, member profile paths, workspace boundaries, and resource budgets. The starter swarm defaults to no network, no agent spawning, no shared secrets, no agent-to-agent permissions, and human approval required.

The current validator supports the narrow TOML subset emitted by Rusty templates; full TOML 1.0 compatibility, schema versioning/migrations, task-contract adapters, capability mediation, OS-level isolation, cancellation, auditable handoffs, and runtime tests remain future gates. Rusty is provider-independent; no ChatGPT dependency is included.

## Public HuffmanMainNode ecosystem

The public project registry is in [manifests/ecosystem.json](manifests/ecosystem.json) and covers the core 18-project HuffmanMainNode engineering portfolio. The master [project index](https://github.com/HuffmanMainNode/HUFFMANMAINNODE-2027/blob/main/PROJECT-INDEX.md) and [portfolio inventory](https://github.com/HuffmanMainNode/HUFFMANMAINNODE-2027/blob/main/PORTFOLIO-INVENTORY.md) provide the broader public account map. Entries are reference-only: Base Camp does not automatically clone, build, execute, or trust them. Each project requires independent license, dependency, provenance, secret and security review before integration.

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
- [OPEN-CAPABILITY-LAB](https://github.com/HuffmanMainNode/OPEN-CAPABILITY-LAB)
- [Huffman-Defensive-Intelligence](https://github.com/HuffmanMainNode/Huffman-Defensive-Intelligence)
- [Open-Intelligence-Exchange](https://github.com/HuffmanMainNode/Open-Intelligence-Exchange)
- [Huffman-Cyber-Observatory](https://github.com/HuffmanMainNode/Huffman-Cyber-Observatory)
- [Huffman-Protocol](https://github.com/HuffmanMainNode/Huffman-Protocol)
- [ZERG-SAFE-WORKSPACES](https://github.com/HuffmanMainNode/ZERG-SAFE-WORKSPACES)
- [ZERG-WORKER-KIT](https://github.com/HuffmanMainNode/ZERG-WORKER-KIT)
- [ZERG-AGENT-CONTINUITY-CENTER](https://github.com/HuffmanMainNode/ZERG-AGENT-CONTINUITY-CENTER)

Private repositories and credentials are out of scope.

## Security boundaries

- No telemetry, background upload, default network listener, remote shell, or automatic swarm join.
- No root-running agents; privileged package installation is a separate operator-confirmed step.
- No credentials in source control, logs, task prompts or generated reports.
- Passive public-source research by default; active testing requires documented authorization and scope.
- No credential theft, phishing, malware deployment, persistence, evasion, destructive actions or unauthorized access workflows.
- Containers are not represented as equivalent to hardened virtual machines.

## Documentation

See [Installation](docs/INSTALLATION.md), [Architecture](docs/ARCHITECTURE.md), [Ecosystem integration map](docs/ECOSYSTEM-MAP.md), [Security model](docs/SECURITY-MODEL.md), [Rusty](docs/RUSTY.md), [Agent communication](docs/AGENT-COMMUNICATION.md), [Tool catalog](docs/TOOL-CATALOG.md), [Rookie guide](docs/ROOKIE-GUIDE.md), [Expert guide](docs/EXPERT-GUIDE.md), [Roadmap](ROADMAP.md), [Contributing](CONTRIBUTING.md), and [Security reporting](SECURITY.md).

## Release standard

A passing unit test is not a penetration test or independent security audit. No military-grade, state-level, or certification claim is made. Public releases require clean-install and upgrade/rollback tests, dependency and license review, secret scanning, SBOM generation, reproducible build evidence, and documented threat-model review.

## License

Apache-2.0. See [LICENSE](LICENSE).
