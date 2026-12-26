use crate::{PathBuf, Value, fs, io, json};
use std::collections::HashMap;

#[derive(Default)]
pub struct Sampler {
    total: u64,
    idle: u64,
    tasks: HashMap<(u32, u64), u64>,
}
fn counter(text: &str) -> Option<(u64, u64)> {
    let nums: Vec<u64> = text
        .lines()
        .next()?
        .split_whitespace()
        .skip(1)
        .take(8)
        .map(str::parse)
        .collect::<Result<_, _>>()
        .ok()?;
    Some((nums.iter().sum(), nums.get(3)? + nums.get(4)?))
}
fn task(stat: &str) -> Option<(&str, u64, u64)> {
    let (name, fields) = stat.split_once('(')?.1.rsplit_once(')')?;
    let v: Vec<_> = fields.split_whitespace().take(20).collect();
    Some((
        name,
        v.get(11)?.parse::<u64>().ok()? + v.get(12)?.parse::<u64>().ok()?,
        v.get(19)?.parse().ok()?,
    ))
}
impl Sampler {
    pub fn sample(&mut self) -> Option<Value> {
        let stat = fs::read_to_string("/proc/stat").ok()?;
        let (total, idle) = counter(&stat)?;
        let dt = total.saturating_sub(self.total).max(1);
        let busy = dt.saturating_sub(idle.saturating_sub(self.idle));
        let cores = stat
            .lines()
            .filter(|s| s.starts_with("cpu"))
            .count()
            .saturating_sub(1);
        let info = fs::read_to_string("/proc/meminfo").ok()?;
        let field = |key: &str| {
            info.lines()
                .find_map(|s| s.strip_prefix(key))?
                .split_whitespace()
                .next()?
                .parse::<u64>()
                .ok()
        };
        let ram = field("MemTotal:")?.max(1);
        let mem = 100 * ram.saturating_sub(field("MemAvailable:")?) / ram;
        let uptime = fs::read_to_string("/proc/uptime")
            .ok()?
            .split('.')
            .next()?
            .parse::<u64>()
            .ok()?;
        let mut top = Vec::new();
        let mut tasks = HashMap::new();
        for entry in fs::read_dir("/proc").ok()?.flatten() {
            let Ok(pid) = entry.file_name().to_string_lossy().parse::<u32>() else {
                continue;
            };
            let Ok(data) = fs::read_to_string(entry.path().join("stat")) else {
                continue;
            };
            let Some((name, ticks, start)) = task(&data) else {
                continue;
            };
            let key = (pid, start);
            let delta = ticks.saturating_sub(*self.tasks.get(&key).unwrap_or(&ticks));
            tasks.insert(key, ticks);
            top.push((delta, pid, name.to_owned()));
        }
        self.tasks = tasks;
        self.total = total;
        self.idle = idle;
        top.sort_unstable_by_key(|x| std::cmp::Reverse(x.0));
        let processes:Vec<_>=top.into_iter().take(7).map(|(ticks,pid,name)|{
            let status=fs::read_to_string(format!("/proc/{pid}/status")).unwrap_or_default();
            let rss=status.lines().find_map(|s|s.strip_prefix("VmRSS:")?.split_whitespace().next()?.parse::<u64>().ok()).unwrap_or_default();
            json!({"pid":pid.to_string(),"name":name,"cpu":ticks as f64*100.*cores as f64/dt as f64,"mem":rss as f64*100./ram as f64})
        }).collect();
        Some(json!({"cpu":(busy*100+dt/2)/dt,"mem":mem,"uptime":uptime,"processes":processes}))
    }
}

pub fn wallpapers(dir: &str) -> io::Result<Vec<String>> {
    let mut files = vec![];
    for f in fs::read_dir(fs::canonicalize(dir)?)? {
        let f = f?;
        let path = f.path();
        let ext = path
            .extension()
            .unwrap_or_default()
            .to_string_lossy()
            .to_ascii_lowercase();
        if matches!(
            ext.as_str(),
            "png" | "jpg" | "jpeg" | "webp" | "bmp" | "gif" | "avif" | "svg"
        ) && f.file_type()?.is_file()
            && let Ok(p) = path.into_os_string().into_string()
        {
            files.push(p)
        }
    }
    files.sort_unstable();
    Ok(files)
}
pub fn mkdir(dir: &str, name: &str) -> io::Result<PathBuf> {
    let base = PathBuf::from(dir);
    if !base.is_absolute() {
        return Err(io::Error::other("Expected absolute path"));
    }
    for i in 1..=999 {
        let path = if i == 1 {
            base.join(name)
        } else {
            base.join(format!("{name} ({i})"))
        };
        match fs::create_dir(&path) {
            Ok(()) => return Ok(path),
            Err(e) if e.kind() == io::ErrorKind::AlreadyExists => continue,
            Err(e) => return Err(e),
        }
    }
    Err(io::Error::other("Too many duplicate names"))
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn cpu_excludes_guest() {
        assert_eq!(counter("cpu 10 5 5 60 10 1 4 5 7 3"), Some((100, 70)))
    }
    #[test]
    fn process_names() {
        assert_eq!(
            task("12 (a ) b) R 1 2 3 4 5 6 7 8 9 10 4 6 0 0 0 0 0 0 99"),
            Some(("a ) b", 10, 99))
        )
    }
    #[test]
    fn files() {
        let dir = env_path();
        fs::create_dir(&dir).unwrap();
        let p = dir.to_str().unwrap();
        mkdir(p, "工作").unwrap();
        assert_eq!(mkdir(p, "工作").unwrap(), dir.join("工作 (2)"));
        fs::write(dir.join("a #\n.JPG"), []).unwrap();
        fs::write(dir.join("b.txt"), []).unwrap();
        assert_eq!(wallpapers(p).unwrap().len(), 1);
        fs::remove_dir_all(dir).unwrap();
    }
    fn env_path() -> PathBuf {
        std::env::temp_dir().join(format!("osu-pop-{}", std::process::id()))
    }
}
