use crate::{Duration, Value, env, io, json, send, thread};
use std::{
    io::{BufRead, BufReader, Read, Write},
    os::unix::net::UnixStream,
    path::PathBuf,
    sync::mpsc::{self, Receiver},
    time::Instant,
};

#[derive(Clone, Debug)]
enum Desktop {
    Niri(PathBuf),
    Hypr(PathBuf),
}
impl Desktop {
    fn detect() -> Option<Self> {
        if let Ok(id) = env::var("HYPRLAND_INSTANCE_SIGNATURE")
            && !id.is_empty()
        {
            return Some(Self::Hypr(
                PathBuf::from(env::var_os("XDG_RUNTIME_DIR")?)
                    .join("hypr")
                    .join(id),
            ));
        }
        env::var_os("NIRI_SOCKET")
            .filter(|s| !s.is_empty())
            .map(|p| Self::Niri(p.into()))
    }
    fn connect(&self, events: bool) -> io::Result<UnixStream> {
        let path = match self {
            Self::Niri(p) => p.clone(),
            Self::Hypr(dir) => dir.join(if events {
                ".socket2.sock"
            } else {
                ".socket.sock"
            }),
        };
        let mut sock = UnixStream::connect(path)?;
        sock.set_write_timeout(Some(Duration::from_secs(1)))?;
        if !events {
            sock.set_read_timeout(Some(Duration::from_secs(1)))?
        } else if matches!(self, Self::Niri(_)) {
            sock.write_all(b"\"EventStream\"\n")?
        }
        Ok(sock)
    }
    fn query(&self, key: &str) -> io::Result<Value> {
        let mut sock = self.connect(false)?;
        match self {
            Self::Niri(_) => {
                writeln!(sock, "{}", json!(key))?;
                let mut data = String::new();
                BufReader::new(sock).read_line(&mut data)?;
                let mut response: Value = serde_json::from_str(&data)?;
                let value = response["Ok"][key].take();
                if value.is_array() {
                    Ok(value)
                } else {
                    Err(io::Error::other(data))
                }
            }
            Self::Hypr(_) => {
                write!(sock, "j/{key}")?;
                let mut data = Vec::new();
                sock.read_to_end(&mut data)?;
                Ok(serde_json::from_slice(&data)?)
            }
        }
    }
    fn state(&self) -> io::Result<Value> {
        match self {
            Self::Niri(_) => normalize(self.query("Workspaces")?, self.query("Windows")?, None),
            Self::Hypr(_) => normalize(
                self.query("workspaces")?,
                self.query("clients")?,
                Some((self.query("monitors")?, self.query("activewindow")?)),
            ),
        }
    }
    fn action(&self, req: &Value, state: &Value) -> io::Result<()> {
        let op = req["op"].as_str().unwrap_or_default();
        let id = req["id"].as_str().unwrap_or_default();
        let ws = req["workspace"].as_str().unwrap_or_default();
        let invalid = || io::Error::other("Invalid desktop action");
        match self {
            Self::Niri(_) => {
                let window = || id.parse::<u64>().map_err(|_| invalid());
                let index = || ws.parse::<u8>().map_err(|_| invalid());
                let action = match op {
                    "switch" => json!({"FocusWorkspace":{"reference":{"Index":index()?}}}),
                    "focus" => json!({"FocusWindow":{"id":window()?}}),
                    "close" => json!({"CloseWindow":{"id":window()?}}),
                    "move" => {
                        let destination = ws.parse::<u64>().map_err(|_| invalid())?;
                        let idx = state["workspaces"]
                            .as_array()
                            .and_then(|list| list.iter().find(|w| w["id"] == destination))
                            .ok_or_else(invalid)?["idx"]
                            .clone();
                        json!({"MoveWindowToWorkspace":{"window_id":window()?,"reference":{"Index":idx},"focus":false}})
                    }
                    _ => return Err(invalid()),
                };
                let mut sock = self.connect(false)?;
                writeln!(sock, "{}", json!({"Action":action}))?;
                let mut data = String::new();
                BufReader::new(sock).read_line(&mut data)?;
                if serde_json::from_str::<Value>(&data)?.get("Ok").is_none() {
                    return Err(io::Error::other(data));
                }
                Ok(())
            }
            Self::Hypr(_) => {
                let dispatch = |cmd: String| -> io::Result<()> {
                    let mut sock = self.connect(false)?;
                    write!(sock, "/dispatch {cmd}")?;
                    let mut data = String::new();
                    sock.read_to_string(&mut data)?;
                    if data.trim() == "ok" {
                        Ok(())
                    } else {
                        Err(io::Error::other(data))
                    }
                };
                if op != "switch"
                    && !id
                        .strip_prefix("0x")
                        .is_some_and(|s| u64::from_str_radix(s, 16).is_ok())
                {
                    return Err(invalid());
                }
                let target = || ws.parse::<i32>().map_err(|_| invalid());
                let focus = || {
                    dispatch(format!("focuswindow address:{id}")).or_else(|_| {
                        dispatch(format!("hl.dsp.focus({{ window = \"address:{id}\" }})"))
                    })
                };
                match op {
                    "switch" => {
                        let n = target()?;
                        dispatch(format!("workspace {n}"))
                            .or_else(|_| dispatch(format!("hl.dsp.focus({{ workspace = {n} }})")))
                    }
                    "focus" => focus(),
                    "close" => dispatch(format!("closewindow address:{id}")),
                    "move" => {
                        let n = target()?;
                        dispatch(format!("movetoworkspacesilent {n},address:{id}")).or_else(|_| {
                            focus()?;
                            dispatch(format!("hl.dsp.window.move({{ workspace = {n} }})"))
                        })
                    }
                    _ => Err(invalid()),
                }
            }
        }
    }
}

fn normalize(ws: Value, wins: Value, hypr: Option<(Value, Value)>) -> io::Result<Value> {
    let h = hypr.is_some();
    let invalid = || io::Error::other("Invalid workspace or window array");
    let monitors = hypr
        .as_ref()
        .and_then(|(m, _)| m.as_array())
        .map(Vec::as_slice)
        .unwrap_or_default();
    let mut spaces = vec![];
    for w in ws.as_array().ok_or_else(invalid)? {
        let Some(id) = w["id"].as_i64() else { continue };
        if h && id < 0 {
            continue;
        }
        let monitor = monitors.iter().find(|m| m["activeWorkspace"]["id"] == id);
        let focused = if h {
            monitor.is_some_and(|m| m["focused"] == true)
        } else {
            w["is_focused"] == true
        };
        let active = focused || monitor.is_some() || w["is_active"] == true;
        let idx = w["idx"].as_i64().unwrap_or(id);
        spaces.push(json!({"id":id,"idx":idx,"active":active,"focused":focused,"urgent":w["is_urgent"]==true||w["urgent"]==true,
            "name":w["name"].as_str().filter(|s|!s.is_empty()).map(str::to_owned).unwrap_or_else(||idx.to_string()),
            "output":w[if h{"monitor"}else{"output"}].as_str().unwrap_or("")}));
    }
    spaces.sort_by_key(|s| s["idx"].as_i64());
    let active = spaces
        .iter()
        .find(|w| w["focused"] == true)
        .or_else(|| spaces.iter().find(|w| w["active"] == true));
    let mut windows = vec![];
    for w in wins.as_array().ok_or_else(invalid)? {
        if h && (w["mapped"] == false || w["hidden"] == true) {
            continue;
        }
        let (id, workspace, focused, size) = if let Some((_, a)) = &hypr {
            (
                w["address"].as_str().unwrap_or("").to_string(),
                &w["workspace"]["id"],
                !a["address"].is_null() && a["address"] == w["address"],
                &w["size"],
            )
        } else {
            (
                w["id"].to_string(),
                &w["workspace_id"],
                w["is_focused"] == true,
                &w["layout"]["window_size"],
            )
        };
        let current = active.is_some_and(|s| s["id"] == *workspace);
        windows.push(json!({"id":id,"workspaceId":workspace,"focused":focused&&current,
            "title":w["title"].as_str().unwrap_or(""),"appId":w[if h{"class"}else{"app_id"}].as_str().unwrap_or(""),
            "width":size[0].as_i64().unwrap_or_default(),"height":size[1].as_i64().unwrap_or_default(),
            "urgent":w["is_urgent"]==true||w["urgent"]==true,"floating":w["floating"]==true||w["is_floating"]==true}));
    }
    let occupied = active.is_some_and(|s| windows.iter().any(|w| w["workspaceId"] == s["id"]));
    Ok(
        json!({"name":if h{"hyprland"}else{"niri"},"workspaces":spaces,"windows":windows,
        "activeWorkspace":active,"occupied":occupied,"focusedWindow":windows.iter().find(|w|w["focused"]==true)}),
    )
}

pub fn snapshot() -> io::Result<Value> {
    Desktop::detect()
        .ok_or_else(|| io::Error::other("Generic Wayland"))?
        .state()
}

pub fn kde() -> bool {
    Desktop::detect().is_none()
        && env::var("XDG_CURRENT_DESKTOP")
            .unwrap_or_default()
            .to_lowercase()
            .contains("kde")
}
pub fn run(actions: Receiver<Value>) {
    if kde() {
        if let Err(e) = crate::plasma::run(Some(actions)) {
            eprintln!("KWin: {e}")
        }
        return;
    }
    let Some(desktop) = Desktop::detect() else {
        return;
    };
    let reader = desktop.clone();
    let (tx, rx) = mpsc::sync_channel(1);
    thread::spawn(move || {
        loop {
            if let Ok(sock) = reader.connect(true) {
                let _ = tx.try_send(());
                for line in BufReader::new(sock).lines().map_while(Result::ok) {
                    if !line.contains("WindowLayoutsChanged")
                        && !line.contains("WindowFocusTimestampChanged")
                    {
                        let _ = tx.try_send(());
                    }
                }
            }
            thread::sleep(Duration::from_secs(2));
        }
    });
    let mut last = Value::Null;
    let mut deadline = Instant::now();
    loop {
        if let Ok(req) = actions.recv_timeout(Duration::from_millis(32)) {
            if let Err(e) = desktop.action(&req, &last) {
                send("error", json!(e.to_string()))
            }
            deadline = Instant::now();
        }
        if rx.try_recv().is_ok() || Instant::now() >= deadline {
            match desktop.state() {
                Ok(state) => {
                    if state != last {
                        last = state;
                        send("desktop", last.clone())
                    }
                    deadline = Instant::now() + Duration::from_secs(10);
                }
                Err(e) => {
                    eprintln!("Desktop IPC: {e}");
                    deadline = Instant::now() + Duration::from_secs(2)
                }
            }
        }
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn niri_order() {
        let s = normalize(
            json!([{"id":8,"idx":2,"is_focused":true},{"id":9,"idx":1}]),
            json!([{"id":91,"workspace_id":8,"is_focused":true}]),
            None,
        )
        .unwrap();
        assert_eq!(s["workspaces"][0]["id"], 9);
        assert_eq!(s["focusedWindow"]["id"], "91");
        assert_eq!(s["occupied"], true);
    }
    #[test]
    fn stale_hypr_focus() {
        let s = normalize(
            json!([{"id":1},{"id":2}]),
            json!([{"workspace":{"id":1},"address":"0xff"}]),
            Some((
                json!([{"focused":true,"activeWorkspace":{"id":2}}]),
                json!({"address":"0xff"}),
            )),
        )
        .unwrap();
        assert!(s["focusedWindow"].is_null());
        assert_eq!(s["occupied"], false);
    }
}
