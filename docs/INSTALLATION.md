# Installation

## Supported baseline

The first installer targets Ubuntu and Debian derivatives with apt. Other distributions are not claimed as supported until clean-install and upgrade tests exist for them.

## Review before execution

```bash
git clone https://github.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP.git
cd HUFFMAN-LINUX-BASE-CAMP
less install.sh
bash install.sh --profile rookie --dry-run
```

Then, if the proposed package list is acceptable:

```bash
bash install.sh --profile rookie
```

The installer asks before changing the host. It uses configured apt repositories only, installs no services, and runs no remote scripts. Do not pipe a remote download into a shell. Inspect changes and keep backups before system-level modifications.
