# Getting started: unpack and install Base Camp

Base Camp is a workstation environment installed on top of an existing Linux distribution. It is **not** a separate Linux operating-system image and does not replace your current OS.

## Easiest path from a Linux terminal

Open a terminal in the extracted repository folder (the folder containing `README.md` and `install.sh`), then run:

```bash
bash get-basecamp.sh --profile rookie --dry-run
bash get-basecamp.sh --profile rookie
```

Choose `developer`, `security`, `research`, or `full` instead of `rookie` when appropriate. The dry run prints the package plan without changing the system.

If you do not have the repository yet, download the small bootstrap first, inspect it, then run it:

```bash
curl --fail --location --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP/main/get-basecamp.sh --output get-basecamp.sh
less get-basecamp.sh
bash get-basecamp.sh --profile rookie
```

The bootstrap downloads the complete source tree into `~/HuffmanBaseCamp` using Git when available, or a GitHub source archive otherwise. It checks the expected project files and rejects unsafe archive paths. It will not overwrite an existing destination.

The GitHub source archive is fetched over HTTPS and checked for expected project files and unsafe paths. A separate signed source-archive attestation is not yet published; do not treat this bootstrap as a cryptographic publisher-signature check.

## Unpack only

```bash
bash get-basecamp.sh --unpack-only
```

This extracts and verifies the source tree without installing system packages.

## Full package profile

```bash
bash get-basecamp.sh --profile full
```

The package installer uses configured apt repositories and asks before changing the machine. It currently supports Ubuntu, Debian, and derivatives that identify themselves as Debian-based. On other Linux distributions, source unpacking still works, but package provisioning is intentionally skipped; Fedora, Arch, and openSUSE package mappings are not yet supported.

## What gets unpacked

The complete source tree includes Rusty source, profile and ecosystem manifests, documentation, policies, and tests. The `developer` and `full` apt profiles install the distro Rust toolchain and build/install Rusty from this source. The current Rusty CLI creates and validates local agent/team/task configuration; it does not launch an operational agent swarm.

## Recovery and troubleshooting

- Existing `~/HuffmanBaseCamp` directories are never overwritten. Choose another path with `--destination PATH` or move the old directory yourself.
- To inspect the proposed package list without installing: `bash install.sh --profile rookie --dry-run`.
- If package installation fails, the source tree remains available; rerun the package installer after resolving the apt error.
- No root privileges are needed to download or unpack source. System package installation may request `sudo`.
- No third-party apt repositories, remote shell, background services, telemetry, or automatic ecosystem-repository cloning are configured.
