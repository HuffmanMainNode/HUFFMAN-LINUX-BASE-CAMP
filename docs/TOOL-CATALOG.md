# Tool catalog

The initial installer profiles install a deliberately small set of distro packages. They are not a full catalogue of every tool in the HuffmanMainNode ecosystem.

| Area | Current baseline | Future optional integrations |
|---|---|---|
| Development | Git, Python, compiler/build basics | language toolchains, testing, packaging |
| DevOps | build and shell quality tools | containers, IaC, deployment review |
| Defensive security | shell checks and package audit foundations | host audit, SBOM, vulnerability triage |
| OSINT | JSON, SQLite, ripgrep | source collection, provenance and evidence workspace |
| Reverse engineering | general development prerequisites | authorized static/dynamic analysis adapters |
| Agent teams | Rusty profile templates | task contracts, scheduler, local sandboxed workers |

Tools must be reviewed for license, provenance, maintenance, permissions and network behavior before being added to an installer profile.
