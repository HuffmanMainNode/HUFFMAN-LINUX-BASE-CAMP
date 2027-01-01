use std::{env, fs, path::Path, process};

const VERSION: &str = env!("CARGO_PKG_VERSION");

fn usage() {
    println!("rusty {VERSION} — Huffman Linux Base Camp");
    println!("\nUSAGE:");
    println!("  rusty help");
    println!("  rusty version");
    println!("  rusty profile list");
    println!("  rusty agent init <path>");
    println!("  rusty agent inspect <path>");
    println!("\nRusty is a local-first foundation. It does not launch agents or connect to a network.");
}

fn template() -> &'static str {
    r#"# Rusty agent identity template.
# This file describes an agent; it does not grant permissions or execute code.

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

fn fail(message: &str) -> ! {
    eprintln!("rusty: {message}");
    process::exit(2);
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
            let target = Path::new(path);
            if target.exists() {
                fail("refusing to overwrite an existing file");
            }
            if let Some(parent) = target.parent() {
                if !parent.as_os_str().is_empty() {
                    fs::create_dir_all(parent).unwrap_or_else(|e| fail(&format!("cannot create parent directory: {e}")));
                }
            }
            fs::write(target, template()).unwrap_or_else(|e| fail(&format!("cannot write template: {e}")));
            println!("Created {}. Review it; no agent was started.", target.display());
        }
        [cmd, sub, path] if cmd == "agent" && sub == "inspect" => {
            let text = fs::read_to_string(path).unwrap_or_else(|e| fail(&format!("cannot read file: {e}")));
            for required in ["[identity]", "[capabilities]", "[policy]", "[execution]"] {
                if !text.lines().any(|line| line.trim() == required) {
                    fail(&format!("missing required section {required}"));
                }
            }
            if !text.contains("approval_required = true") {
                fail("approval_required must be true in the starter policy");
            }
            if !text.contains("privileged = false") {
                fail("privileged must be false in the starter policy");
            }
            println!("Structure and baseline safety fields present. This is not a full TOML parser or security certification.");
        }
        _ => {
            usage();
            process::exit(2);
        }
    }
}
