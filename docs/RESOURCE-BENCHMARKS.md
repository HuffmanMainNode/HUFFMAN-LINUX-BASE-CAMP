# Resource Benchmarks

## Purpose

Measure whether Rusty and its minimal installation are genuinely lightweight instead of relying on assumptions based on language choice or source size.

## Measurement matrix

| Measurement | Method | Required context |
|---|---|---|
| Release binary size | Record exact artifact bytes | Target, toolchain, commit |
| Dynamic dependencies | `ldd` or platform equivalent | OS image and architecture |
| Cold-start latency | 30 repeated invocations; report median and p95 | CPU, storage, OS |
| Peak resident memory | `/usr/bin/time -v` or equivalent | Command and environment |
| Idle resource use | Confirm no resident process after command exit | Process listing |
| Minimal install disk use | Measure before/after on clean VM | Package list and image |
| CLI correctness | Run complete smoke and test suite | Commit and CI run |

## Baseline commands

On Linux, from a release build:

```bash
cargo build --release --locked
stat -c '%n %s bytes' target/release/rusty
ldd target/release/rusty
/usr/bin/time -v target/release/rusty --version
/usr/bin/time -v target/release/rusty profile list
```

Repeat timing commands at least 30 times and report median and p95. Keep cold-cache and warm-cache measurements separate if the environment permits reliable control. Do not compare results from different machines as if they were equivalent.

## Required evidence record

Each published benchmark must include:

- Repository commit SHA and release artifact checksum.
- Distribution, kernel, architecture and CPU model.
- RAM and storage details.
- Rust compiler and linker versions.
- Exact command and environment.
- Raw observations, sample count, median and p95.
- Whether the run was in a VM, container or bare metal.
- Known sources of measurement noise.

## Acceptance

Do not publish a “lightweight” numerical claim until results are reproducible on at least one modest reference machine and one additional Linux environment. Do not invent target numbers before measuring. A successful CI run establishes correctness for the tested workflow, not resource performance.
