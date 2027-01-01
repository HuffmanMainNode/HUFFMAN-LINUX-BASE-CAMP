# Architecture

Base Camp is organized as independent layers:

1. Distribution packages provide the host toolchain.
2. Rusty provides local commands and, in later releases, policy-controlled orchestration.
3. Agent profiles describe identities; task contracts describe individual work.
4. Capability adapters expose only explicitly enabled local tools.
5. Optional integrations are separately configured and disabled by default.

The initial Rusty CLI is deliberately non-executing: it can create and inspect an agent profile template. No task scheduler, AI provider, agent execution runtime, remote listener, or multi-agent transport is shipped yet.

Future runtime components must be isolated behind interfaces and tested independently. The user workstation remains authoritative; no central service is required.
