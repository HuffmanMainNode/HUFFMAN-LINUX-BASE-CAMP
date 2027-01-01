# Installation

Base Camp is a workstation environment layered on an existing Linux distribution, not a standalone Linux OS image.

## Quick path

From an already extracted repository:

```bash
bash get-basecamp.sh --profile rookie --dry-run
bash get-basecamp.sh --profile rookie
```

For a complete package profile, use `--profile full` after reviewing the dry-run package list.

If you have not downloaded the repository, first fetch and inspect the bootstrap:

```bash
curl --fail --location --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP/main/get-basecamp.sh --output get-basecamp.sh
less get-basecamp.sh
bash get-basecamp.sh --profile rookie
```

The bootstrap downloads the complete source tree to `~/HuffmanBaseCamp`, validates required project files, and does not overwrite an existing destination. Git is preferred; a GitHub source archive is used if Git is unavailable. Use `--unpack-only` to extract source without installing packages.

## Supported package profiles

The source bootstrap runs in Bash on Linux. Package installation currently supports Ubuntu, Debian, and Debian-based derivatives with apt. Other Linux distributions can unpack and inspect the source, but their package profiles are not yet implemented.

Profiles: `rookie`, `developer`, `security`, `research`, and `full`.

The package installer uses configured apt repositories only, asks before changing the host, and does not add third-party sources or run remote scripts. The `developer` and `full` profiles install the distro Rust toolchain and build/install Rusty.

## Safety and scope

- Unpacking source does not require root.
- System package installation may require sudo and is separately confirmed.
- Existing destination directories are never overwritten.
- No services, remote shell, telemetry, agent execution, or automatic ecosystem-repository cloning are enabled.
- Installing a tool does not authorize testing systems or targets.
