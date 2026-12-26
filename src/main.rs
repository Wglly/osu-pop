mod desktop;
mod drop_action;
mod network;
mod plasma;
mod search;
mod system;
use serde_json::{Value, json};
use std::{
    env, fs,
    io::{self, BufRead, Write},
    os::unix::process::CommandExt,
    path::PathBuf,
    process::Command,
    thread,
    time::Duration,
};

const PRESET: &str = include_str!("../assets/cinematic.json");
fn send(topic: &str, data: Value) {
    if writeln!(
        io::stdout().lock(),
        "{}",
        json!({"topic":topic,"data":data})
    )
    .is_err()
    {
        std::process::exit(0)
    }
}

fn serve() {
    let (tx, rx) = std::sync::mpsc::channel();
    thread::spawn(move || desktop::run(rx));
    thread::spawn(|| {
        let mut sampler = system::Sampler::default();
        loop {
            if let Some(data) = sampler.sample() {
                send("resources", data)
            }
            thread::sleep(Duration::from_secs(3));
        }
    });
    let (scan, requests) = std::sync::mpsc::channel::<Value>();
    thread::spawn(move || {
        while let Ok(mut req) = requests.recv() {
            while let Ok(next) = requests.try_recv() {
                req = next
            }
            let dir = req["path"].as_str().unwrap_or_default();
            let data = system::wallpapers(dir);
            send("wallpapers", json!({"path":dir,"items":data.ok()}));
        }
    });
    let (network_tx, network_rx) = std::sync::mpsc::sync_channel(1);
    thread::spawn(move || {
        while network_rx.recv().is_ok() {
            network::refresh()
        }
    });
    let mut apps = search::Index::default();
    for line in io::stdin().lock().lines().map_while(Result::ok) {
        let Ok(req) = serde_json::from_str::<Value>(&line) else {
            continue;
        };
        match req["op"].as_str() {
            Some("drop") => {
                thread::spawn(move || drop_action::handle(req));
            }
            Some("index") => apps.replace(&req["apps"]),
            Some("search") => send("matches", apps.search(&req)),
            Some("wallpapers") => {
                let _ = scan.send(req);
            }
            Some("network") => {
                let _ = network_tx.try_send(());
            }
            Some("mkdir") => {
                thread::spawn(move || {
                    let path = req["path"].as_str().unwrap_or_default();
                    let name = if req["english"] == true {
                        "New Folder"
                    } else {
                        "新建文件夹"
                    };
                    match system::mkdir(path, name) {
                        Ok(created) => send("created", json!({"path":path,"created":created})),
                        Err(e) => send("created", json!({"path":path,"error":e.to_string()})),
                    }
                });
            }
            _ => {
                let _ = tx.send(req);
            }
        }
    }
}

fn main() -> io::Result<()> {
    let mut args = env::args_os().skip(1);
    let first = args.next();
    let exe = env::current_exe()?;
    let root = exe
        .ancestors()
        .skip(1)
        .find(|p| p.join("shell.qml").is_file())
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from(env!("CARGO_MANIFEST_DIR")));
    let mut qs = Command::new("qs");
    qs.arg("-p").arg(root.join("shell.qml"));
    match first.as_deref().and_then(|v| v.to_str()) {
        Some("serve") => {
            serve();
            return Ok(());
        }
        Some("stop") => {
            qs.arg("kill");
        }
        Some("ipc") => {
            qs.args(["ipc", "call", "osu"]).args(args);
        }
        Some("check") => {
            let mut s = system::Sampler::default();
            let state = if desktop::kde() {
                plasma::run(None).map_err(|e| io::Error::other(e.to_string()))?
            } else {
                desktop::snapshot()?
            };
            println!(
                "{}: {} workspaces, {} windows, occupied={}, resources={}",
                state["name"],
                state["workspaces"].as_array().unwrap().len(),
                state["windows"].as_array().unwrap().len(),
                state["occupied"],
                s.sample().is_some()
            );
            return Ok(());
        }
        Some("--help" | "-h") => {
            println!("osu-pop [run | stop | check | ipc <method> [arguments...]]");
            return Ok(());
        }
        None | Some("run") => {
            let dir = env::var_os("XDG_CONFIG_HOME")
                .map(PathBuf::from)
                .unwrap_or_else(|| {
                    PathBuf::from(env::var_os("HOME").unwrap_or_default()).join(".config")
                })
                .join("osu-pop-rust");
            fs::create_dir_all(&dir)?;
            match fs::File::create_new(dir.join("config.json")) {
                Ok(mut file) => file.write_all(b"{}\n")?,
                Err(e) if e.kind() == io::ErrorKind::AlreadyExists => (),
                Err(e) => return Err(e),
            }
            qs.arg("-n")
                .env("OSU_POP_BIN", exe)
                .env("OSU_POP_MOTION", PRESET);
        }
        _ => return Err(io::Error::other("See osu-pop --help")),
    }
    Err(qs.exec())
}

#[test]
fn preset() {
    let v: Value = serde_json::from_str(PRESET).unwrap();
    let a = &v["appearance"];
    assert_eq!(v["name"], "Cinematic Glider");
    for (speed, ms, fx) in [
        ("Default", 620, 260),
        ("Fast", 420, 180),
        ("Slow", 820, 380),
    ] {
        for (kind, time) in [("Spatial", ms), ("Effects", fx)] {
            let key = format!("expressive{speed}{kind}");
            assert_eq!(a["animDurations"][&key], time);
            assert_eq!(a["curves"][&key].as_array().unwrap().len(), 6);
        }
    }
}
