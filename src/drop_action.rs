// Treat drag data as untrusted. Never evaluate text or execute dropped desktop files.
use serde_json::{Value, json};
use std::{
    env,
    fs::{self, OpenOptions},
    io::{self, Write},
    os::unix::fs::OpenOptionsExt,
    path::{Path, PathBuf},
    process::Command,
};

fn kind(path: &Path) -> &'static str {
    if path.is_dir() {
        return "folder";
    }
    match path
        .extension()
        .and_then(|s| s.to_str())
        .unwrap_or_default()
        .to_lowercase()
        .as_str()
    {
        "png" | "jpg" | "jpeg" | "webp" | "bmp" | "avif" => "image",
        "mp3" | "ogg" | "opus" | "wav" | "flac" | "m4a" | "aac" => "audio",
        "zip" | "tar" | "gz" | "xz" | "bz2" | "7z" | "rar" | "zst" => "archive",
        "desktop" => "app",
        _ => "file",
    }
}

fn local(raw: &str) -> io::Result<PathBuf> {
    let p = Path::new(raw);
    if !p.is_absolute() || raw.contains(['\n', '\r']) {
        return Err(io::Error::other("Invalid local path"));
    }
    let path = p.canonicalize()?;
    if !(path.is_file() || path.is_dir())
        || path
            .as_os_str()
            .as_encoded_bytes()
            .iter()
            .any(|b| matches!(b, b'\r' | b'\n'))
    {
        return Err(io::Error::other("Unsupported file"));
    }
    Ok(path)
}

fn append(name: &str, text: &str) -> io::Result<String> {
    let dir = env::var_os("XDG_DATA_HOME")
        .map(PathBuf::from)
        .filter(|p| p.is_absolute())
        .unwrap_or_else(|| {
            PathBuf::from(env::var_os("HOME").unwrap_or_default()).join(".local/share")
        })
        .join("osu-pop");
    fs::create_dir_all(&dir)?;
    let path = dir.join(name);
    let mut file = OpenOptions::new()
        .create(true)
        .append(true)
        .mode(0o600)
        .open(&path)?;
    writeln!(file, "{text}")?;
    Ok(path.display().to_string())
}

fn perform(req: &Value) -> io::Result<Value> {
    let raw = req["value"].as_str().unwrap_or_default();
    let action = req["action"].as_str().unwrap_or_default();
    if action == "note" {
        return Ok(json!({"message":append("notes.txt",raw)?}));
    }
    let path = local(raw)?;
    let ty = kind(&path);
    let mut result = json!({"kind":ty,"path":path,"size":path.metadata()?.len()});
    match action {
        "inspect" => {}
        "queue" if ty == "audio" => {
            result["message"] = json!(append("playlist.m3u8", &path.to_string_lossy())?)
        }
        "terminal" if ty == "folder" => {
            let mut last = None;
            for cmd in ["xdg-terminal-exec", "konsole", "alacritty", "kitty", "foot"] {
                match Command::new(cmd).current_dir(&path).status() {
                    Ok(status) if status.success() => return Ok(result),
                    Ok(_) => return Err(io::Error::other(cmd)),
                    Err(e) => last = Some(e),
                }
            }
            return Err(last.unwrap());
        }
        "extract" if ty == "archive" => {
            if !Command::new("ark")
                .arg("--extract")
                .arg(path)
                .status()?
                .success()
            {
                return Err(io::Error::other("Ark"));
            }
        }
        _ => return Err(io::Error::other("Unsupported action")),
    }
    Ok(result)
}

pub fn handle(req: Value) {
    let mut result = perform(&req).unwrap_or_else(|e| json!({"error":e.to_string()}));
    result["token"] = req["token"].clone();
    result["action"] = req["action"].clone();
    crate::send("drop", result)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn untrusted_inputs() {
        for p in [
            "file:///etc/hosts",
            "https://example.org",
            "./relative",
            "/dev/null",
            "/tmp/x\ny",
        ] {
            assert!(local(p).is_err())
        }
        assert!(perform(&json!({"value":"/etc/hosts","action":"terminal"})).is_err());
    }
    #[test]
    fn types() {
        for (f, t) in [
            ("A.JPEG", "image"),
            ("a b.OGG", "audio"),
            ("data.tar.zst", "archive"),
            ("app.desktop", "app"),
            ("image.jpg.sh", "file"),
        ] {
            assert_eq!(kind(Path::new(f)), t)
        }
    }
}
