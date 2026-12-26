// KWin sends desktop and window updates through separate Wayland objects.
// Keep proxies out of the QML process and publish one model per dispatch.
use crate::{Value, json, send};
use std::{
    collections::BTreeMap,
    sync::{Arc, Mutex, mpsc::Receiver},
    thread,
};
use wayland_client::{Connection, Dispatch, QueueHandle, protocol::wl_registry as registry};
use wayland_protocols_plasma::{
    plasma_virtual_desktop::client::{
        org_kde_plasma_virtual_desktop as desk, org_kde_plasma_virtual_desktop_management as desks,
    },
    plasma_window_management::client::{
        org_kde_plasma_window as win, org_kde_plasma_window_management as wins,
    },
};
type Desk = desk::OrgKdePlasmaVirtualDesktop;
type Window = win::OrgKdePlasmaWindow;
type Desks = desks::OrgKdePlasmaVirtualDesktopManagement;
type Windows = wins::OrgKdePlasmaWindowManagement;

#[derive(Default, Clone)]
struct Client {
    handle: Option<Window>,
    title: String,
    app: String,
    flags: u32,
    desktops: Vec<String>,
    width: u32,
    height: u32,
    ready: bool,
}
#[derive(Default, Clone)]
struct Model {
    workspaces: Vec<(String, String, Desk)>,
    active: String,
    windows: BTreeMap<String, Client>,
}
impl Dispatch<registry::WlRegistry, ()> for Model {
    fn event(
        _: &mut Self,
        proxy: &registry::WlRegistry,
        event: registry::Event,
        _: &(),
        _: &Connection,
        q: &QueueHandle<Self>,
    ) {
        if let registry::Event::Global {
            name,
            interface,
            version,
        } = event
        {
            match interface.as_str() {
                "org_kde_plasma_virtual_desktop_management" => {
                    proxy.bind::<Desks, _, _>(name, version.min(2), q, ());
                }
                "org_kde_plasma_window_management" if version >= 13 => {
                    proxy.bind::<Windows, _, _>(name, version.min(18), q, ());
                }
                _ => {}
            }
        }
    }
}
impl Dispatch<Desks, ()> for Model {
    fn event(
        model: &mut Self,
        proxy: &Desks,
        event: desks::Event,
        _: &(),
        _: &Connection,
        q: &QueueHandle<Self>,
    ) {
        match event {
            desks::Event::DesktopCreated {
                desktop_id,
                position,
            } => {
                let handle = proxy.get_virtual_desktop(desktop_id.clone(), q, desktop_id.clone());
                model.workspaces.insert(
                    (position as usize).min(model.workspaces.len()),
                    (desktop_id, String::new(), handle),
                )
            }
            desks::Event::DesktopRemoved { desktop_id } => {
                model.workspaces.retain(|d| d.0 != desktop_id)
            }
            _ => {}
        }
    }
}
impl Dispatch<Desk, String> for Model {
    fn event(
        model: &mut Self,
        _: &Desk,
        event: desk::Event,
        id: &String,
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        match event {
            desk::Event::Activated => model.active = id.clone(),
            desk::Event::Name { name } => {
                if let Some(d) = model.workspaces.iter_mut().find(|d| d.0 == *id) {
                    d.1 = name
                }
            }
            _ => {}
        }
    }
}
impl Dispatch<Windows, ()> for Model {
    fn event(
        model: &mut Self,
        proxy: &Windows,
        event: wins::Event,
        _: &(),
        _: &Connection,
        q: &QueueHandle<Self>,
    ) {
        if let wins::Event::WindowWithUuid { uuid, .. } = event {
            let handle = proxy.get_window_by_uuid(uuid.clone(), q, uuid.clone());
            model.windows.insert(
                uuid,
                Client {
                    handle: Some(handle),
                    ..Default::default()
                },
            );
        }
    }
}
impl Dispatch<Window, String> for Model {
    fn event(
        model: &mut Self,
        proxy: &Window,
        event: win::Event,
        id: &String,
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        let Some(w) = model.windows.get_mut(id) else {
            return;
        };
        match event {
            win::Event::Unmapped => {
                model.windows.remove(id);
                proxy.destroy()
            }
            win::Event::InitialState => w.ready = true,
            win::Event::TitleChanged { title } => w.title = title,
            win::Event::AppIdChanged { app_id } => w.app = app_id,
            win::Event::StateChanged { flags } => w.flags = flags,
            win::Event::VirtualDesktopEntered { id } => w.desktops.push(id),
            win::Event::VirtualDesktopLeft { is } => w.desktops.retain(|d| *d != is),
            win::Event::Geometry { width, height, .. } => {
                w.width = width;
                w.height = height
            }
            _ => {}
        }
    }
}
const ACTIVE: u32 = 1;
const MINIMIZED: u32 = 2;
const ALL: u32 = 0x40;
const URGENT: u32 = 0x80;
const SKIP_TASKBAR: u32 = 0x1000;
impl Model {
    fn snapshot(&self) -> Value {
        let spaces:Vec<_>=self.workspaces.iter().enumerate().map(|(i,(id,name,_))|{
            json!({"id":id,"idx":i+1,"name":name,"active":self.active==*id,"focused":self.active==*id,"output":"","urgent":false})
        }).collect();
        let mut occupied = false;
        let mut windows = vec![];
        for (id, w) in &self.windows {
            if !w.ready || w.flags & SKIP_TASKBAR != 0 {
                continue;
            }
            let here =
                w.flags & ALL != 0 || w.desktops.is_empty() || w.desktops.contains(&self.active);
            let workspace = if here { &self.active } else { &w.desktops[0] };
            occupied |= here && w.flags & MINIMIZED == 0;
            windows.push(
                json!({"id":id,"title":w.title,"appId":w.app,"workspaceId":workspace,
                "focused":here&&w.flags&ACTIVE!=0,"urgent":w.flags&URGENT!=0,"floating":true,
                "width":w.width,"height":w.height}),
            );
        }
        json!({"name":"kwin","occupied":occupied,"windows":windows,"workspaces":spaces,
            "activeWorkspace":spaces.iter().find(|w|w["active"]==true),
            "focusedWindow":windows.iter().find(|w|w["focused"]==true)})
    }
    fn action(&self, req: &Value) {
        let ws = req["workspace"].as_str().unwrap_or_default();
        let target = self.workspaces.iter().find(|d| d.0 == ws);
        if req["op"] == "switch" {
            if let Some(d) = target {
                d.2.request_activate()
            }
            return;
        }
        let Some(w) = self.windows.get(req["id"].as_str().unwrap_or_default()) else {
            return;
        };
        let Some(handle) = &w.handle else { return };
        match req["op"].as_str() {
            Some("focus") => handle.set_state(ACTIVE | MINIMIZED, ACTIVE),
            Some("close") => handle.close(),
            Some("move") if target.is_some() && w.flags & ALL == 0 => {
                if !w.desktops.iter().any(|d| d == ws) {
                    handle.request_enter_virtual_desktop(ws.to_owned())
                }
                for d in &w.desktops {
                    if d != ws {
                        handle.request_leave_virtual_desktop(d.clone())
                    }
                }
            }
            _ => {}
        }
    }
}

pub fn run(actions: Option<Receiver<Value>>) -> Result<Value, Box<dyn std::error::Error>> {
    let conn = Connection::connect_to_env()?;
    let mut queue = conn.new_event_queue::<Model>();
    conn.display().get_registry(&queue.handle(), ());
    let mut model = Model::default();
    // Registry, managers, then the per-window and per-workspace objects.
    for _ in 0..3 {
        queue.roundtrip(&mut model)?;
    }
    let mut last = model.snapshot();
    let Some(actions) = actions else {
        return Ok(last);
    };
    let shared = Arc::new(Mutex::new(model.clone()));
    let handles = shared.clone();
    thread::spawn(move || {
        for action in actions {
            handles.lock().unwrap().action(&action);
            if conn.flush().is_err() {
                break;
            }
        }
    });
    send("desktop", last.clone());
    loop {
        queue.blocking_dispatch(&mut model)?;
        let state = model.snapshot();
        if last != state {
            *shared.lock().unwrap() = model.clone();
            last = state;
            send("desktop", last.clone());
        }
    }
}

#[test]
fn minimized_windows_do_not_cover_desktop() {
    let mut m = Model::default();
    m.windows.insert(
        "test".into(),
        Client {
            ready: true,
            flags: MINIMIZED,
            ..Default::default()
        },
    );
    assert_eq!(m.snapshot()["occupied"], false);
    m.windows.get_mut("test").unwrap().flags = ACTIVE;
    assert_eq!(m.snapshot()["focusedWindow"]["id"], "test");
    assert_eq!(m.snapshot()["occupied"], true);
}
