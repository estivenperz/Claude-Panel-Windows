use std::fs::{create_dir_all, OpenOptions};
use std::io::Write;
use std::path::PathBuf;
use std::time::{SystemTime, UNIX_EPOCH};

#[derive(Clone, Debug)]
pub struct HostPaths {
    pub data_dir: PathBuf,
    pub log_file: PathBuf,
}

pub fn resolve_paths() -> HostPaths {
    let base = std::env::var_os("LOCALAPPDATA")
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("USERPROFILE").map(PathBuf::from))
        .unwrap_or_else(std::env::temp_dir);

    let data_dir = base.join("ClaudePanel");
    let log_file = data_dir.join("claude-panel.log");

    HostPaths { data_dir, log_file }
}

pub fn log(paths: &HostPaths, level: &str, message: &str) {
    let timestamp = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|duration| duration.as_secs())
        .unwrap_or_default();

    let line = format!("[{timestamp}] [{level}] {message}");

    eprintln!("{line}");

    if let Err(error) = create_dir_all(&paths.data_dir) {
        eprintln!("[ERROR] Could not create application data directory: {error}");
        return;
    }

    match OpenOptions::new()
        .create(true)
        .append(true)
        .open(&paths.log_file)
    {
        Ok(mut file) => {
            if let Err(error) = writeln!(file, "{line}") {
                eprintln!("[ERROR] Could not write application log: {error}");
            }
        }
        Err(error) => eprintln!("[ERROR] Could not open application log: {error}"),
    }
}
