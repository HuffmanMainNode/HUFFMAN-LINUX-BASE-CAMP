# Rookie path

Start with the dry-run. Learn the terminal, Git basics, Python virtual environments, and how to read package-manager output. Do not run commands you cannot explain. Keep projects in a dedicated workspace and commit source changes frequently.

Rusty can create a descriptive agent profile:

```bash
cargo run -- agent init agents/my-first-agent.toml
cargo run -- agent inspect agents/my-first-agent.toml
```

The profile does not start an agent or grant tools. Read it before editing.
