use crate::{Value, json};
#[derive(Default)]
pub struct Index(Vec<Entry>);
struct Entry {
    name: String,
    metadata: String,
}
impl Index {
    pub fn replace(&mut self, apps: &Value) {
        self.0 = apps
            .as_array()
            .into_iter()
            .flatten()
            .map(|app| Entry {
                name: app["name"].as_str().unwrap_or("").to_lowercase(),
                metadata: app["metadata"].as_str().unwrap_or("").to_lowercase(),
            })
            .collect()
    }
    pub fn search(&self, req: &Value) -> Value {
        let text = req["query"].as_str().unwrap_or("").trim().to_lowercase();
        let words: Vec<_> = text.split_whitespace().collect();
        let mut hits = vec![];
        for (i, app) in self.0.iter().enumerate() {
            let rank = if app.name == text {
                0
            } else if app.name.starts_with(&text) {
                1
            } else if app.name.contains(&text) {
                2
            } else if words.iter().all(|w| app.name.contains(w)) {
                3
            } else if words
                .iter()
                .all(|w| app.name.contains(w) || app.metadata.contains(w))
            {
                4
            } else {
                continue;
            };
            hits.push((rank, i));
        }
        // The frontend supplies locale-sorted entries. Preserve that order for ties.
        hits.sort_unstable();
        let indices: Vec<_> = hits.into_iter().map(|(_, i)| i).collect();
        json!({"token":req["token"],"indices":indices})
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn ranking() {
        let mut index = Index::default();
        index.replace(&json!([{"name":"Editor","metadata":"code"},{"name":"Visual Studio Code"},{"name":"Code Blocks"},{"name":"Code"}]));
        let result = index.search(&json!({"query":" CODE ","token":42}));
        assert_eq!(result, json!({"indices":[3,2,1,0],"token":42}));
    }
    #[test]
    fn multilingual() {
        let mut index = Index::default();
        index.replace(&json!([{"name":"文件管理器","metadata":"Dolphin KDE System"}]));
        assert_eq!(
            index.search(&json!({"query":"kde 文件"}))["indices"],
            json!([0])
        );
        assert_eq!(
            index.search(&json!({"query":"不存在"}))["indices"],
            json!([])
        );
    }
}
