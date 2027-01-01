# Tool catalog

The curated machine-readable catalogue is [manifests/tool-catalog.json](../manifests/tool-catalog.json). It separates the current apt baseline from optional tools that require independent review. Reference entries are not bundled, downloaded, or executed automatically.

## Current profile coverage

- **Development:** Git, Python, compiler/build tooling, Rust, C/C++ debugging and source inspection.
- **DevOps:** rootless-oriented Podman tooling, Buildah, Skopeo and Ansible Core.
- **Defensive security:** Lynis, AppArmor utilities, package integrity review, GPG, ClamAV CLI and packet inspection.
- **OSINT and evidence:** SQLite, JSON tooling, PDF extraction, OCR, metadata inspection, DNS utilities and WHOIS.
- **Reverse engineering:** binutils, file identification, GDB, strace and ltrace.
- **Agent engineering:** Rusty identity and swarm composition templates; execution runtime is not yet shipped.

## Adding tools

Before a tool enters an install profile, review its upstream source, license, maintainer activity, package provenance, dependency graph, privilege requirements, network behavior and uninstall path. Prefer distribution packages. Do not add remote shell installers or unverified repositories.

Active scanning and testing tools must be clearly labeled and require explicit operator authorization. OSINT workflows remain passive by default.
