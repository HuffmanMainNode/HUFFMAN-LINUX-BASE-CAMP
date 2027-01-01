# Security model

## Trust boundaries

The operator, operating system, package repositories, downloaded source projects, external providers, and agent-generated content are distinct trust domains. A public GitHub repository is not automatically trusted code.

## Defaults

- No telemetry, remote shell, listener, background upload, or automatic swarm join.
- No root-running agent process.
- No secrets in source control, logs, task prompts, or generated reports.
- No network capability unless explicitly configured for a specific task.
- Passive OSINT by default; active testing requires documented authorization and scope.
- Agent identity files do not grant execution permission.

## Required future controls

Strict schema validation, per-task allowlists, sandboxing, resource budgets, cancellation, audit logs with redaction, dependency pinning, SBOM, provenance, secret scanning, and adversarial tests are release gates. This document is a design baseline, not proof that all controls are implemented.
