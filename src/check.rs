use super::*;
use std::collections::{HashMap, HashSet};

struct Audit {
    count: usize,
    tsv: bool,
}
impl Audit {
    fn issue(&mut self, file: &str, line: usize, expected: &str, actual: &str) {
        self.count += 1;
        let actual: String = actual
            .chars()
            .take(90)
            .map(|c| if c.is_control() { ' ' } else { c })
            .collect();
        if self.tsv {
            let expected = expected.replace(char::is_control, " ");
            println!("{file}\t{line}\t{expected}\t{actual}\treview source and rerun check");
        } else {
            println!("{file}:{line} expected {expected}, found [{actual}]. Review source and rerun check.");
        }
    }
    fn require(&mut self, file: &str, line: usize, expected: &str, actual: &str) {
        if expected != actual {
            self.issue(file, line, expected, actual)
        }
    }
}
fn req_id(id: &str) -> bool {
    id.split_once('-').is_some_and(|(prefix, num)| {
        !prefix.is_empty()
            && prefix.bytes().all(|b| b.is_ascii_uppercase())
            && num.len() >= 4
            && num.bytes().all(|b| b.is_ascii_digit())
    })
}
pub fn audit(dir: &Path, tsv: bool) -> io::Result<bool> {
    let mut a = Audit { count: 0, tsv };
    if tsv {
        println!("file\tline\texpected\tobserved\tnext")
    }
    let rev = read(dir, "revision.txt")?;
    let rev = rev.trim();
    if !token(rev) {
        a.issue("revision.txt", 1, "revision token", rev)
    }
    let author = read(dir, "author.txt")?;
    let author = author.trim().to_ascii_lowercase();
    if !token(&author) {
        a.issue("author.txt", 1, "one author ID", &author)
    }
    for name in ["request.md", "design.md", "reference.md", "delivery.md"] {
        if !filled(&read(dir, name)?) {
            a.issue(name, 1, "completed input", "blank or placeholder")
        }
    }
    let kit = read(dir, "kit.txt")?;
    a.require("kit.txt", 1, KIT.trim(), kit.trim());
    let source = read(dir, "kit-revision.txt")?;
    let commit = source.trim();
    if !commit_id(commit) {
        a.issue("kit-revision.txt", 1, "full kit commit", commit)
    }
    for stage in &STAGES[3..] {
        if let Err(e) = expectation(dir, stage, rev, commit) {
            a.issue(
                &format!("{stage}-expected.md"),
                1,
                "frozen assessment for this revision",
                &e.to_string(),
            )
        }
    }
    let mut reviewers = HashSet::new();
    reviewers.insert(author);
    for &(file, template) in FILES.iter().filter(|(f, _)| f.ends_with(".tsv")) {
        let header = template.lines().next().unwrap();
        let content = read(dir, file)?;
        let mut lines = content.lines();
        let actual = lines.next().unwrap_or_default();
        if actual != header {
            a.issue(file, 1, header, actual);
            continue;
        }
        let fields: Vec<_> = header.split('\t').collect();
        let mandatory: &[&str] = match file {
            "reviews.tsv" => &STAGES,
            "gates.tsv" => &["G0", "G1", "G2", "G3", "G4", "G5"],
            _ => &[],
        };
        let mut seen = HashSet::new();
        let mut parents = vec![];
        for (idx, line) in lines.enumerate() {
            let n = idx + 2;
            let row: Vec<_> = line.split('\t').map(str::trim).collect();
            if row.len() != fields.len() {
                a.issue(
                    file,
                    n,
                    "one value per column",
                    &format!("{} columns", row.len()),
                );
                continue;
            }
            let key = row[0];
            if file != "capabilities.tsv" && !seen.insert(key) {
                a.issue(file, n, "unique record ID", key)
            }
            if file == "gates.tsv" && key == "G6" {
                continue;
            }
            if !mandatory.is_empty() && !mandatory.contains(&key) {
                a.issue(file, n, "known stage or gate", key)
            }
            for (i, item) in row.iter().enumerate() {
                if !filled(item) {
                    a.issue(
                        file,
                        n,
                        &format!("completed {}", fields[i]),
                        "blank or placeholder",
                    )
                }
            }
            if file == "capabilities.tsv" {
                seen.insert(key);
                a.require(file, n, "VERIFIED", row[6]);
                continue;
            }
            a.require(
                file,
                n,
                rev,
                if file == "gates.tsv" { row[2] } else { row[1] },
            );
            a.require(
                file,
                n,
                "PASS",
                row[fields.iter().position(|v| *v == "status").unwrap()],
            );
            if file == "requirements.tsv" {
                if !req_id(key) {
                    a.issue(file, n, "PREFIX-0001 format", key)
                }
                if row[3] != "ROOT" {
                    parents.push((n, key, row[3]))
                }
                if row[5]
                    .split_whitespace()
                    .filter(|v| matches!(*v, "SHALL" | "SHOULD" | "MAY"))
                    .count()
                    != 1
                {
                    a.issue(file, n, "one uppercase normative verb", key)
                }
                a.require(file, n, "Approved", row[8]);
            }
            if file == "reviews.tsv"
                && (!token(row[2]) || !reviewers.insert(row[2].to_ascii_lowercase()))
            {
                a.issue(
                    file,
                    n,
                    "distinct reviewer instance ID different from author",
                    row[2],
                )
            }
        }
        if seen.is_empty() {
            a.issue(file, 2, "at least one record", "none")
        }
        for needed in mandatory {
            if !seen.contains(needed) {
                a.issue(file, 1, needed, "missing")
            }
        }
        let above: HashMap<_, _> = parents.iter().map(|&(_, key, up)| (key, up)).collect();
        for (n, key, parent) in parents {
            // A chain longer than the list of records never reaches ROOT.
            let mut top = Some(&parent);
            for _ in 0..=above.len() {
                top = top.and_then(|id| above.get(id));
            }
            if top.is_some() && parent != key {
                a.issue(file, n, "a parent chain that ends at ROOT", parent)
            }
            if parent == key || !seen.contains(parent) {
                a.issue(file, n, "different existing parent ID or ROOT", parent)
            }
        }
    }
    if !tsv {
        println!("{} structural issue(s) in G0-G5 records. Evidence content, reviewer independence and release authority require separate verification.",a.count)
    }
    Ok(a.count == 0)
}
