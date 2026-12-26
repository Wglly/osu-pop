use crate::{Command, Value, json, send};
use std::collections::{BTreeMap, HashSet};

fn query(args: &[&str]) -> String {
    Command::new("nmcli")
        .env("LC_ALL", "C")
        .args(["-w", "4", "-t", "-e", "no"])
        .args(args)
        .output()
        .ok()
        .filter(|o| o.status.success())
        .map(|o| String::from_utf8_lossy(&o.stdout).into_owned())
        .unwrap_or_default()
}

// Put SSID last so literal colons and backslashes do not split the name.
fn networks(raw: &str, profiles: &str) -> Vec<Value> {
    let known: HashSet<_> = profiles
        .lines()
        .filter_map(|s| s.strip_prefix("802-11-wireless:"))
        .collect();
    let mut best = BTreeMap::new();
    for line in raw.lines() {
        let mut fields = line.splitn(4, ':');
        let (Some(active), Some(signal), Some(security), Some(ssid)) =
            (fields.next(), fields.next(), fields.next(), fields.next())
        else {
            continue;
        };
        if ssid.is_empty() {
            continue;
        }
        let active = active == "yes";
        let signal = signal.parse::<u8>().unwrap_or_default().min(100);
        let candidate = (active, signal, security);
        best.entry(ssid)
            .and_modify(|old: &mut (bool, u8, &str)| {
                if (active, signal) > (old.0, old.1) {
                    *old = candidate
                }
            })
            .or_insert(candidate);
    }
    let mut sorted: Vec<_> = best.into_iter().collect();
    sorted.sort_by_key(|(_, (active, signal, _))| std::cmp::Reverse((*active, *signal)));
    sorted
        .into_iter()
        .map(|(ssid, (active, signal, security))| {
            json!({"ssid":ssid,"active":active,"signal":signal,"security":security,
            "known":known.contains(ssid),"open":security.is_empty()||security=="--"})
        })
        .collect()
}
pub fn refresh() {
    let radio = query(&["radio", "wifi"]);
    let enabled = radio.trim() == "enabled";
    let items = if enabled {
        networks(
            &query(&[
                "-f",
                "ACTIVE,SIGNAL,SECURITY,SSID",
                "dev",
                "wifi",
                "list",
                "--rescan",
                "no",
            ]),
            &query(&["-f", "TYPE,NAME", "connection", "show"]),
        )
    } else {
        vec![]
    };
    let mut data = if let Some(active) = items.first().filter(|a| a["active"] == true) {
        json!({"kind":"wifi","name":active["ssid"],"signal":active["signal"]})
    } else {
        query(&["-f", "TYPE,STATE,CONNECTION", "device", "status"])
            .lines()
            .find_map(|line| {
                let name = line.strip_prefix("ethernet:connected:")?;
                Some(json!({"kind":"wired","name":name,"signal":100}))
            })
            .unwrap_or(json!({"kind":"offline","name":"","signal":0}))
    };
    data["radio"] = json!(enabled);
    data["items"] = Value::Array(items);
    send("network", data)
}

#[test]
fn active_wins_and_ssid_keeps_delimiters() {
    let items = networks(
        "no:95:WPA2:家:里|5G\nyes:42:WPA2:家:里|5G\nno:99::Guest",
        "802-11-wireless:家:里|5G",
    );
    assert_eq!(items.len(), 2);
    assert_eq!(items[0]["ssid"], "家:里|5G");
    assert_eq!(items[0]["signal"], 42);
    assert_eq!(items[0]["known"], true);
    assert_eq!(items[1]["open"], true);
}
