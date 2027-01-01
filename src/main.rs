use std::{env, fs, path::Path, process};

const VERSION: &str = env!("CARGO_PKG_VERSION");

fn usage() {
    println!("rusty {VERSION} — Huffman Linux Base Camp");
    println!("\nUSAGE:");
    println!("  rusty help | version | profile list");
    println!("  rusty agent init <path> | inspect <path>");
    println!("  rusty swarm init <path> | inspect <path>");
    println!("  rusty task init <path> | inspect <path>");
    println!("\nRusty creates local configuration only. It does not launch agents or connect to a network.");
}

fn agent_template() -> &'static str {
    r#"# Descriptive agent identity; no authority is granted by this file.
[identity]
id = "example-researcher"
display_name = "Example Researcher"
role = "research"
purpose = "Document a narrowly scoped research task."

[capabilities]
tools = []
network = false
filesystem_scope = "workspace-only"
privileged = false

[policy]
approval_required = true
allowed_targets = []
denied_actions = ["credential-theft", "phishing", "malware", "persistence", "evasion", "destructive-actions", "unauthorized-access"]

[execution]
max_tasks = 1
max_runtime_seconds = 300
max_output_bytes = 1048576
"#
}

fn swarm_template() -> &'static str {
    r#"# Composition plan only. No workers are launched by this file.
[swarm]
id = "my-local-team"
description = "A small, operator-owned team for one project."
max_agents = 3
max_parallel_tasks = 1
network = false

[governance]
human_approval_required = true
allow_agent_spawning = false
allow_agent_to_agent_permissions = false
shared_secrets = false
workspace_scope = "./workspace"

[[members]]
agent_profile = "./agents/planner.toml"
role = "planner"

[[members]]
agent_profile = "./agents/implementer.toml"
role = "implementer"

[[members]]
agent_profile = "./agents/reviewer.toml"
role = "reviewer"
"#
}

fn task_template() -> &'static str {
    r#"# Task contract. This file does not execute the task.
[task]
id = "task-001"
title = "Describe one bounded task"
objective = "State the expected outcome and why it is needed."
status = "draft"

[scope]
workspace = "./workspace"
allowed_paths = ["./workspace"]
denied_paths = ["~/.ssh", "~/.config", "/etc", "/root"]
authorized_targets = []
network = false

[execution]
assigned_agent = "example-researcher"
allowed_tools = []
max_runtime_seconds = 300
max_output_bytes = 1048576
human_approval_required = true

[acceptance]
checks = ["List concrete tests or evidence required for completion."]
deliverables = ["Describe expected files or reports."]
"#
}

fn fail(message: &str) -> ! {
    eprintln!("rusty: {message}");
    process::exit(2);
}

fn write_new(path: &str, contents: &str, kind: &str) {
    let target = Path::new(path);
    if target.exists() {
        fail("refusing to overwrite an existing file");
    }
    if let Some(parent) = target.parent() {
        if !parent.as_os_str().is_empty() {
            fs::create_dir_all(parent)
                .unwrap_or_else(|e| fail(&format!("cannot create parent directory: {e}")));
        }
    }
    fs::write(target, contents).unwrap_or_else(|e| fail(&format!("cannot write {kind}: {e}")));
    println!(
        "Created {}. Review it; nothing was executed.",
        target.display()
    );
}

fn inspect_sections(path: &str, sections: &[&str], required: &[&str]) {
    let text = fs::read_to_string(path).unwrap_or_else(|e| fail(&format!("cannot read file: {e}")));
    for section in sections {
        if !text.lines().any(|line| line.trim() == *section) {
            fail(&format!("missing required section {section}"));
        }
    }
    for field in required {
        if !text.contains(field) {
            fail(&format!("missing required baseline field: {field}"));
        }
    }
    println!("Required sections and baseline fields present. This is a basic text check, not strict TOML validation or a security certification.");
}

fn main() {
    let args: Vec<String> = env::args().skip(1).collect();
    match args.as_slice() {
        [] => usage(),
        [cmd] if cmd == "help" || cmd == "--help" || cmd == "-h" => usage(),
        [cmd] if cmd == "version" || cmd == "--version" || cmd == "-V" => {
            println!("rusty {VERSION}");
        }
        [cmd, sub] if cmd == "profile" && sub == "list" => {
            println!("rookie\ndeveloper\nsecurity\nresearch\nfull");
        }
        [cmd, sub, path] if cmd == "agent" && sub == "init" => {
            write_new(path, agent_template(), "agent profile");
        }
        [cmd, sub, path] if cmd == "agent" && sub == "inspect" => {
            inspect_sections(
                path,
                &["[identity]", "[capabilities]", "[policy]", "[execution]"],
                &[
                    "approval_required = true",
                    "privileged = false",
                    "network = false",
                ],
            );
        }
        [cmd, sub, path] if cmd == "swarm" && sub == "init" => {
            write_new(path, swarm_template(), "swarm composition");
        }
        [cmd, sub, path] if cmd == "swarm" && sub == "inspect" => {
            inspect_sections(
                path,
                &["[swarm]", "[governance]", "[[members]]"],
                &[
                    "human_approval_required = true",
                    "allow_agent_spawning = false",
                    "network = false",
                ],
            );
        }
        [cmd, sub, path] if cmd == "task" && sub == "init" => {
            write_new(path, task_template(), "task contract");
        }
        [cmd, sub, path] if cmd == "task" && sub == "inspect" => {
            inspect_sections(
                path,
                &["[task]", "[scope]", "[execution]", "[acceptance]"],
                &[
                    "network = false",
                    "human_approval_required = true",
                    "max_runtime_seconds = 300",
                ],
            );
        }
        _ => {
            usage();
            process::exit(2);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::{agent_template, swarm_template, task_template};

    #[test]
    fn agent_template_is_deny_by_default() {
        let template = agent_template();
        assert!(template.contains("tools = []"));
        assert!(template.contains("network = false"));
        assert!(template.contains("privileged = false"));
        assert!(template.contains("approval_required = true"));
    }

    #[test]
    fn swarm_template_requires_human_governance() {
        let template = swarm_template();
        assert!(template.contains("human_approval_required = true"));
        assert!(template.contains("allow_agent_spawning = false"));
        assert!(template.contains("shared_secrets = false"));
        assert!(template.contains("max_parallel_tasks = 1"));
    }

    #[test]
    fn task_template_is_scoped_and_approval_gated() {
        let template = task_template();
        assert!(template.contains("network = false"));
        assert!(template.contains("human_approval_required = true"));
        assert!(template.contains("allowed_paths = [\"./workspace\"]"));
    }
}
