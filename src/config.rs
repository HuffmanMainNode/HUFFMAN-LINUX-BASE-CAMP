use std::{
    collections::BTreeMap,
    fs,
    path::{Component, Path},
};

const MAX_CONFIG_BYTES: u64 = 1_048_576;
const MAX_RUNTIME_SECONDS: u64 = 86_400;
const MAX_OUTPUT_BYTES: u64 = 10_485_760;

#[derive(Clone, Copy, Debug)]
pub enum Kind {
    Agent,
    Swarm,
    Task,
}

#[derive(Debug, PartialEq)]
enum Value {
    String(String),
    Bool(bool),
    Integer(u64),
    Strings(Vec<String>),
}

#[derive(Default)]
struct Document {
    sections: BTreeMap<String, BTreeMap<String, Value>>,
    members: Vec<BTreeMap<String, Value>>,
}

fn error(message: impl Into<String>) -> String {
    message.into()
}

fn strip_comment(line: &str) -> &str {
    let mut quoted = false;
    let mut escaped = false;
    for (index, ch) in line.char_indices() {
        if escaped {
            escaped = false;
            continue;
        }
        if quoted && ch == '\\' {
            escaped = true;
            continue;
        }
        if ch == '"' {
            quoted = !quoted;
        } else if ch == '#' && !quoted {
            return &line[..index];
        }
    }
    line
}

fn parse_string(raw: &str) -> Result<String, String> {
    let raw = raw.trim();
    if raw.len() < 2 || !raw.starts_with('"') || !raw.ends_with('"') {
        return Err(error("expected a double-quoted string"));
    }
    let inner = &raw[1..raw.len() - 1];
    let mut result = String::new();
    let mut chars = inner.chars();
    while let Some(ch) = chars.next() {
        if ch == '"' {
            return Err(error("unescaped quote inside string"));
        }
        if ch == '\\' {
            match chars.next() {
                Some('"') => result.push('"'),
                Some('\\') => result.push('\\'),
                _ => return Err(error("unsupported string escape")),
            }
        } else if ch.is_control() {
            return Err(error("control characters are not permitted in strings"));
        } else {
            result.push(ch);
        }
    }
    Ok(result)
}

fn split_array(raw: &str) -> Result<Vec<String>, String> {
    let mut parts = Vec::new();
    let mut start = 0;
    let mut quoted = false;
    let mut escaped = false;
    for (index, ch) in raw.char_indices() {
        if escaped {
            escaped = false;
            continue;
        }
        if quoted && ch == '\\' {
            escaped = true;
            continue;
        }
        if ch == '"' {
            quoted = !quoted;
        } else if ch == ',' && !quoted {
            parts.push(raw[start..index].trim().to_owned());
            start = index + 1;
        }
    }
    if quoted || escaped {
        return Err(error("unterminated string in array"));
    }
    if !raw[start..].trim().is_empty() {
        parts.push(raw[start..].trim().to_owned());
    } else if !parts.is_empty() {
        return Err(error("trailing comma in arrays is not supported"));
    }
    parts.into_iter().map(|part| parse_string(&part)).collect()
}

fn parse_value(raw: &str) -> Result<Value, String> {
    let raw = raw.trim();
    if raw == "true" {
        return Ok(Value::Bool(true));
    }
    if raw == "false" {
        return Ok(Value::Bool(false));
    }
    if raw.starts_with('"') {
        return parse_string(raw).map(Value::String);
    }
    if raw.starts_with('[') && raw.ends_with(']') {
        return split_array(&raw[1..raw.len() - 1]).map(Value::Strings);
    }
    if let Ok(number) = raw.parse::<u64>() {
        return Ok(Value::Integer(number));
    }
    Err(error(
        "unsupported value; use a string, boolean, unsigned integer, or string array",
    ))
}

fn parse_document(input: &str, kind: Kind) -> Result<Document, String> {
    let mut document = Document::default();
    let mut current = String::new();

    for (line_number, raw_line) in input.lines().enumerate() {
        let line = strip_comment(raw_line).trim();
        if line.is_empty() {
            continue;
        }

        if line.starts_with("[[") && line.ends_with("]]") {
            let name = line[2..line.len() - 2].trim();
            if name != "members" || !matches!(kind, Kind::Swarm) {
                return Err(error(format!(
                    "line {}: unsupported array table {line}",
                    line_number + 1
                )));
            }
            document.members.push(BTreeMap::new());
            current = "members".to_owned();
            continue;
        }

        if line.starts_with('[') && line.ends_with(']') {
            let name = line[1..line.len() - 1].trim();
            if name.is_empty() || name.contains('.') || name.contains(' ') {
                return Err(error(format!(
                    "line {}: invalid table header",
                    line_number + 1
                )));
            }
            if name == "members" {
                return Err(error(format!(
                    "line {}: members must use [[members]]",
                    line_number + 1
                )));
            }
            if document.sections.contains_key(name) {
                return Err(error(format!(
                    "line {}: duplicate table [{name}]",
                    line_number + 1
                )));
            }
            document.sections.insert(name.to_owned(), BTreeMap::new());
            current = name.to_owned();
            continue;
        }

        let Some((key, raw_value)) = line.split_once('=') else {
            return Err(error(format!(
                "line {}: expected key = value",
                line_number + 1
            )));
        };
        let key = key.trim();
        if key.is_empty()
            || !key
                .chars()
                .all(|ch| ch.is_ascii_alphanumeric() || ch == '_')
        {
            return Err(error(format!("line {}: invalid key", line_number + 1)));
        }
        if current.is_empty() {
            return Err(error(format!(
                "line {}: key appears before a table",
                line_number + 1
            )));
        }
        let value = parse_value(raw_value)
            .map_err(|message| error(format!("line {}: {message}", line_number + 1)))?;

        let table = if current == "members" {
            document
                .members
                .last_mut()
                .ok_or_else(|| error("member table is missing"))?
        } else {
            document
                .sections
                .get_mut(&current)
                .ok_or_else(|| error("table is missing"))?
        };
        if table.insert(key.to_owned(), value).is_some() {
            return Err(error(format!(
                "line {}: duplicate key {key}",
                line_number + 1
            )));
        }
    }

    Ok(document)
}

fn table<'a>(document: &'a Document, name: &str) -> Result<&'a BTreeMap<String, Value>, String> {
    document
        .sections
        .get(name)
        .ok_or_else(|| error(format!("missing required table [{name}]")))
}

fn allowed_keys(
    table_name: &str,
    values: &BTreeMap<String, Value>,
    allowed: &[&str],
) -> Result<(), String> {
    for key in values.keys() {
        if !allowed.contains(&key.as_str()) {
            return Err(error(format!("unknown key {key} in [{table_name}]")));
        }
    }
    Ok(())
}

fn get<'a>(
    values: &'a BTreeMap<String, Value>,
    key: &str,
    table_name: &str,
) -> Result<&'a Value, String> {
    values
        .get(key)
        .ok_or_else(|| error(format!("missing required key {key} in [{table_name}]")))
}

fn string(values: &BTreeMap<String, Value>, key: &str, section: &str) -> Result<String, String> {
    match get(values, key, section)? {
        Value::String(value) if !value.trim().is_empty() => Ok(value.clone()),
        Value::String(_) => Err(error(format!("{key} in [{section}] must not be empty"))),
        _ => Err(error(format!("{key} in [{section}] must be a string"))),
    }
}

fn boolean(values: &BTreeMap<String, Value>, key: &str, section: &str) -> Result<bool, String> {
    match get(values, key, section)? {
        Value::Bool(value) => Ok(*value),
        _ => Err(error(format!("{key} in [{section}] must be a boolean"))),
    }
}

fn integer(values: &BTreeMap<String, Value>, key: &str, section: &str) -> Result<u64, String> {
    match get(values, key, section)? {
        Value::Integer(value) if *value > 0 => Ok(*value),
        Value::Integer(_) => Err(error(format!(
            "{key} in [{section}] must be greater than zero"
        ))),
        _ => Err(error(format!(
            "{key} in [{section}] must be an unsigned integer"
        ))),
    }
}

fn strings(
    values: &BTreeMap<String, Value>,
    key: &str,
    section: &str,
) -> Result<Vec<String>, String> {
    match get(values, key, section)? {
        Value::Strings(items) => Ok(items.clone()),
        _ => Err(error(format!(
            "{key} in [{section}] must be an array of strings"
        ))),
    }
}

fn safe_relative_path(value: &str) -> bool {
    let path = Path::new(value);
    !value.is_empty()
        && !value.starts_with('~')
        && !value.contains('\\')
        && !value.contains(':')
        && !path.is_absolute()
        && path
            .components()
            .all(|component| matches!(component, Component::Normal(_) | Component::CurDir))
}

fn validate_agent(document: &Document) -> Result<(), String> {
    if document
        .sections
        .keys()
        .any(|name| !["identity", "capabilities", "policy", "execution"].contains(&name.as_str()))
        || !document.members.is_empty()
    {
        return Err(error("agent profile contains an unsupported table"));
    }
    let identity = table(document, "identity")?;
    allowed_keys(
        "identity",
        identity,
        &["id", "display_name", "role", "purpose"],
    )?;
    for key in ["id", "display_name", "role", "purpose"] {
        string(identity, key, "identity")?;
    }

    let capabilities = table(document, "capabilities")?;
    allowed_keys(
        "capabilities",
        capabilities,
        &["tools", "network", "filesystem_scope", "privileged"],
    )?;
    strings(capabilities, "tools", "capabilities")?;
    let filesystem_scope = string(capabilities, "filesystem_scope", "capabilities")?;
    if filesystem_scope != "workspace-only" {
        return Err(error("filesystem_scope must be workspace-only"));
    }
    if boolean(capabilities, "network", "capabilities")?
        || boolean(capabilities, "privileged", "capabilities")?
    {
        return Err(error(
            "network and privileged capabilities are disabled in this Rusty configuration profile",
        ));
    }

    let policy = table(document, "policy")?;
    allowed_keys(
        "policy",
        policy,
        &["approval_required", "allowed_targets", "denied_actions"],
    )?;
    if !boolean(policy, "approval_required", "policy")? {
        return Err(error("human approval must remain enabled"));
    }
    strings(policy, "allowed_targets", "policy")?;
    strings(policy, "denied_actions", "policy")?;

    let execution = table(document, "execution")?;
    allowed_keys(
        "execution",
        execution,
        &["max_tasks", "max_runtime_seconds", "max_output_bytes"],
    )?;
    if integer(execution, "max_tasks", "execution")? > 128
        || integer(execution, "max_runtime_seconds", "execution")? > MAX_RUNTIME_SECONDS
        || integer(execution, "max_output_bytes", "execution")? > MAX_OUTPUT_BYTES
    {
        return Err(error(
            "agent execution budget exceeds the supported safe bounds",
        ));
    }
    Ok(())
}

fn validate_swarm(document: &Document) -> Result<(), String> {
    if document
        .sections
        .keys()
        .any(|name| !["swarm", "governance"].contains(&name.as_str()))
    {
        return Err(error("swarm plan contains an unsupported table"));
    }
    let swarm = table(document, "swarm")?;
    allowed_keys(
        "swarm",
        swarm,
        &[
            "id",
            "description",
            "max_agents",
            "max_parallel_tasks",
            "network",
        ],
    )?;
    string(swarm, "id", "swarm")?;
    string(swarm, "description", "swarm")?;
    let max_agents = integer(swarm, "max_agents", "swarm")?;
    let parallel = integer(swarm, "max_parallel_tasks", "swarm")?;
    if max_agents > 64 || parallel > max_agents {
        return Err(error("swarm size or parallelism exceeds supported bounds"));
    }
    if boolean(swarm, "network", "swarm")? {
        return Err(error(
            "network access is disabled in this Rusty configuration profile",
        ));
    }

    let governance = table(document, "governance")?;
    allowed_keys(
        "governance",
        governance,
        &[
            "human_approval_required",
            "allow_agent_spawning",
            "allow_agent_to_agent_permissions",
            "shared_secrets",
            "workspace_scope",
        ],
    )?;
    if !boolean(governance, "human_approval_required", "governance")?
        || boolean(governance, "allow_agent_spawning", "governance")?
        || boolean(governance, "allow_agent_to_agent_permissions", "governance")?
        || boolean(governance, "shared_secrets", "governance")?
    {
        return Err(error(
            "swarm governance must remain approval-gated with spawning, agent permissions, and shared secrets disabled",
        ));
    }
    let workspace = string(governance, "workspace_scope", "governance")?;
    if !safe_relative_path(&workspace) {
        return Err(error(
            "workspace_scope must be a safe relative path without parent traversal",
        ));
    }

    if document.members.is_empty() || document.members.len() as u64 > max_agents {
        return Err(error("member count must be between one and max_agents"));
    }
    for member in &document.members {
        allowed_keys("members", member, &["agent_profile", "role"])?;
        let profile = string(member, "agent_profile", "members")?;
        string(member, "role", "members")?;
        if !safe_relative_path(&profile) {
            return Err(error(
                "agent_profile must be a safe relative path without parent traversal",
            ));
        }
    }
    Ok(())
}

fn validate_task(document: &Document) -> Result<(), String> {
    if document
        .sections
        .keys()
        .any(|name| !["task", "scope", "execution", "acceptance"].contains(&name.as_str()))
        || !document.members.is_empty()
    {
        return Err(error("task contract contains an unsupported table"));
    }
    let task = table(document, "task")?;
    allowed_keys("task", task, &["id", "title", "objective", "status"])?;
    for key in ["id", "title", "objective", "status"] {
        string(task, key, "task")?;
    }

    let scope = table(document, "scope")?;
    allowed_keys(
        "scope",
        scope,
        &[
            "workspace",
            "allowed_paths",
            "denied_paths",
            "authorized_targets",
            "network",
        ],
    )?;
    let workspace = string(scope, "workspace", "scope")?;
    if !safe_relative_path(&workspace) {
        return Err(error(
            "workspace must be a safe relative path without parent traversal",
        ));
    }
    let allowed = strings(scope, "allowed_paths", "scope")?;
    if allowed.is_empty()
        || allowed.iter().any(|path| {
            !safe_relative_path(path) || !Path::new(path).starts_with(Path::new(&workspace))
        })
    {
        return Err(error(
            "allowed_paths must remain inside workspace and contain safe relative paths only",
        ));
    }
    strings(scope, "denied_paths", "scope")?;
    strings(scope, "authorized_targets", "scope")?;
    if boolean(scope, "network", "scope")? {
        return Err(error(
            "network access is disabled in this Rusty configuration profile",
        ));
    }

    let execution = table(document, "execution")?;
    allowed_keys(
        "execution",
        execution,
        &[
            "assigned_agent",
            "allowed_tools",
            "max_runtime_seconds",
            "max_output_bytes",
            "human_approval_required",
        ],
    )?;
    string(execution, "assigned_agent", "execution")?;
    strings(execution, "allowed_tools", "execution")?;
    if integer(execution, "max_runtime_seconds", "execution")? > MAX_RUNTIME_SECONDS
        || integer(execution, "max_output_bytes", "execution")? > MAX_OUTPUT_BYTES
    {
        return Err(error("task execution budget exceeds supported bounds"));
    }
    if !boolean(execution, "human_approval_required", "execution")? {
        return Err(error("human approval must remain enabled"));
    }

    let acceptance = table(document, "acceptance")?;
    allowed_keys("acceptance", acceptance, &["checks", "deliverables"])?;
    if strings(acceptance, "checks", "acceptance")?.is_empty()
        || strings(acceptance, "deliverables", "acceptance")?.is_empty()
    {
        return Err(error(
            "acceptance checks and deliverables must not be empty",
        ));
    }
    Ok(())
}

fn validate_text(input: &str, kind: Kind) -> Result<(), String> {
    let document = parse_document(input, kind)?;
    match kind {
        Kind::Agent => validate_agent(&document),
        Kind::Swarm => validate_swarm(&document),
        Kind::Task => validate_task(&document),
    }
}

pub fn inspect(path: &str, kind: Kind) -> Result<(), String> {
    let target = Path::new(path);
    let metadata = fs::symlink_metadata(target)
        .map_err(|e| error(format!("cannot inspect configuration file: {e}")))?;
    if metadata.file_type().is_symlink() || !metadata.is_file() {
        return Err(error(
            "configuration must be a regular file, not a symlink or special file",
        ));
    }
    if metadata.len() > MAX_CONFIG_BYTES {
        return Err(error("configuration exceeds the 1 MiB size limit"));
    }
    let bytes =
        fs::read(target).map_err(|e| error(format!("cannot read configuration file: {e}")))?;
    if bytes.len() as u64 > MAX_CONFIG_BYTES {
        return Err(error("configuration exceeds the 1 MiB size limit"));
    }
    let input = String::from_utf8(bytes).map_err(|_| error("configuration must be valid UTF-8"))?;
    validate_text(&input, kind)?;
    println!("Configuration passed Rusty's strict schema checks. No task or agent was executed.");
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{validate_text, Kind};

    const VALID_TASK: &str = r#"
[task]
id = "task-001"
title = "A bounded task"
objective = "Produce a verified result."
status = "draft"

[scope]
workspace = "./workspace"
allowed_paths = ["./workspace"]
denied_paths = ["/etc", "~/.ssh"]
authorized_targets = []
network = false

[execution]
assigned_agent = "researcher"
allowed_tools = []
max_runtime_seconds = 300
max_output_bytes = 1048576
human_approval_required = true

[acceptance]
checks = ["Tests pass."]
deliverables = ["Report."]
"#;

    #[test]
    fn accepts_valid_task_contract() {
        assert!(validate_text(VALID_TASK, Kind::Task).is_ok());
    }

    #[test]
    fn rejects_unknown_fields() {
        let invalid = VALID_TASK.replace("network = false", "network = false\nremote_shell = true");
        assert!(validate_text(&invalid, Kind::Task)
            .unwrap_err()
            .contains("unknown key"));
    }

    #[test]
    fn rejects_duplicate_keys() {
        let invalid = VALID_TASK.replace("network = false", "network = false\nnetwork = true");
        assert!(validate_text(&invalid, Kind::Task)
            .unwrap_err()
            .contains("duplicate key"));
    }

    #[test]
    fn rejects_network_enablement() {
        let invalid = VALID_TASK.replace("network = false", "network = true");
        assert!(validate_text(&invalid, Kind::Task)
            .unwrap_err()
            .contains("network access is disabled"));
    }

    #[test]
    fn rejects_parent_traversal() {
        let invalid = VALID_TASK.replace("./workspace", "../outside");
        assert!(validate_text(&invalid, Kind::Task)
            .unwrap_err()
            .contains("safe relative path"));
    }

    #[test]
    fn rejects_windows_style_paths_on_every_platform() {
        let backslash = VALID_TASK.replace("./workspace", r"..\\outside");
        assert!(validate_text(&backslash, Kind::Task)
            .unwrap_err()
            .contains("safe relative path"));
        let drive = VALID_TASK.replace("./workspace", r"C:\\Windows");
        assert!(validate_text(&drive, Kind::Task)
            .unwrap_err()
            .contains("safe relative path"));
    }

    #[test]
    fn rejects_malformed_values() {
        let invalid = VALID_TASK.replace("max_runtime_seconds = 300", "max_runtime_seconds = 3.0");
        assert!(validate_text(&invalid, Kind::Task)
            .unwrap_err()
            .contains("unsupported value"));
    }
}
