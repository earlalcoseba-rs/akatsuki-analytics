use std::{
    collections::BTreeSet,
    env, fs, io,
    path::{Path, PathBuf},
    process::ExitCode,
};
mod check;

const HELP: &str = "pbi-team 0.3.0 | run from the kit folder
  demo
  new TASK-ID
  packet TASK-ID GF-01|GF-02|GF-03|GF-04|GF-05 [--reveal]
  check TASK-ID [--tsv]    structural audit for the full G0-G5 route
Only new writes files. A structural check cannot grant approval or release.";
const STAGES: [&str; 5] = ["GF-01", "GF-02", "GF-03", "GF-04", "GF-05"];
macro_rules! templates {
    ($($name:literal),+) => { &[$(($name,include_str!(concat!("../templates/task/",$name)))),+] }
}
const FILES: &[(&str, &str)] = templates!(
    "author.txt",
    "revision.txt",
    "request.md",
    "design.md",
    "reference.md",
    "delivery.md",
    "requirements.tsv",
    "reviews.tsv",
    "gates.tsv",
    "capabilities.tsv"
);

fn token(value: &str) -> bool {
    !value.is_empty()
        && value.len() <= 64
        && value.starts_with(|c: char| c.is_ascii_alphanumeric())
        && value
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_')
}
fn safe_dir(p: &Path) -> io::Result<()> {
    if !fs::symlink_metadata(p)?.is_dir() {
        return Err(io::Error::other("expected a real directory"));
    }
    Ok(())
}
fn task(id: &str, create: bool) -> io::Result<PathBuf> {
    if !token(id) || !id.contains('-') {
        return Err(io::Error::other(
            "use an alphanumeric task ID containing a dash, e.g. BI-123",
        ));
    }
    let base = Path::new("work");
    if create {
        fs::create_dir_all(base)?
    }
    safe_dir(base)?;
    let folder = base.join(id);
    if create {
        fs::create_dir(&folder)?;
        for (file, content) in FILES {
            fs::write(folder.join(file), content)?
        }
    }
    safe_dir(&folder)?;
    Ok(folder)
}
fn read(dir: &Path, name: &str) -> io::Result<String> {
    let path = dir.join(name);
    let load = || {
        let meta = fs::symlink_metadata(&path)?;
        if !meta.is_file() || meta.len() > 4_194_304 {
            return Err(io::Error::other("expected a regular text file up to 4 MiB"));
        }
        Ok(fs::read_to_string(&path)?
            .trim_start_matches('\u{feff}')
            .replace("\r\n", "\n"))
    };
    load().map_err(|e| io::Error::new(e.kind(), format!("{name}: {e}")))
}
fn filled(s: &str) -> bool {
    !s.trim().is_empty()
        && !s.contains("[[")
        && !matches!(
            s.trim().to_uppercase().as_str(),
            "TBD" | "TODO" | "UNKNOWN" | "-" | "N/A" | "PENDING"
        )
}
fn ready(dir: &Path, file: &str) -> io::Result<String> {
    let s = read(dir, file)?;
    if !filled(&s) {
        return Err(io::Error::other(format!("complete {file} before sharing")));
    }
    Ok(s)
}
fn expectation(dir: &Path, stage: &str, revision: &str) -> io::Result<String> {
    let file = format!("{stage}-expected.md");
    let s = ready(dir, &file)?;
    if s.lines().next() != Some(revision) || !filled(&s.lines().skip(1).collect::<String>()) {
        return Err(io::Error::other(format!(
            "{file} needs the exact revision on line 1 and a frozen assessment below it"
        )));
    }
    Ok(s)
}
fn packet(dir: &Path, stage: &str, reveal: bool) -> io::Result<String> {
    let rev = ready(dir, "revision.txt")?;
    let rev = rev.trim();
    if !token(rev) {
        return Err(io::Error::other("invalid revision token"));
    }
    let files: &[&str] = match (stage, reveal) {
        ("GF-01" | "GF-03", false) => &["design.md"],
        ("GF-02", false) => &["request.md", "design.md"],
        ("GF-04", false) => &["reference.md"],
        ("GF-05", false) => &["request.md"],
        ("GF-04" | "GF-05", true) => &["delivery.md"],
        _ => {
            return Err(io::Error::other(
                "use GF-01..GF-05. Only GF-04 and GF-05 accept --reveal",
            ))
        }
    };
    let mut out = format!(
        "{}\n# Assigned review {stage} | revision {rev}\n",
        include_str!("../hosts/goldfish.txt")
    );
    if reveal {
        out.push_str(&format!(
            "\n## Stage two | frozen independent assessment\n{}\n",
            expectation(dir, stage, rev)?
        ));
    } else if matches!(stage, "GF-04" | "GF-05") {
        out.push_str("\nStage one only. Start with the revision token alone on line 1. Return the independent assessment and stop.\n");
    }
    for file in files {
        out.push_str(&format!("\n## Input {file}\n{}\n", ready(dir, file)?))
    }
    Ok(out)
}
fn demo() -> io::Result<()> {
    let mut sets = [BTreeSet::new(), BTreeSet::new(), BTreeSet::new()];
    let mut detail = vec![];
    for row in include_str!("../examples/claims.tsv").lines().skip(1) {
        let parts: Vec<_> = row.split('\t').collect();
        let [line, id, cat] = parts.as_slice() else {
            return Err(io::Error::other("invalid fixture"));
        };
        sets[match *cat {
            "A" => 0,
            "B" => 1,
            _ => return Err(io::Error::other("unknown category")),
        }]
        .insert(*id);
        sets[2].insert(*id);
        if *id == "103" {
            detail.push(*line)
        }
    }
    let counts = sets.map(|s| s.len());
    if counts != [2, 2, 3] || detail != ["4", "5"] {
        return Err(io::Error::other("fixture mismatch"));
    }
    println!("Synthetic reference | A={} B={} distinct total={} | claim 103 lines {} | DAX and SQL unrun",counts[0],counts[1],counts[2],detail.join(", "));
    Ok(())
}
fn run(args: &[&str]) -> io::Result<bool> {
    match args {
        [] | ["--help"] | ["help"] => println!("{HELP}"),
        ["demo"] => demo()?,
        ["new", id] => println!(
            "Created {}. Replace bracketed fields before sharing.",
            task(id, true)?.display()
        ),
        ["packet", id, stage] | ["packet", id, stage, "--reveal"] => {
            print!("{}", packet(&task(id, false)?, stage, args.len() == 4)?)
        }
        ["check", id] | ["check", id, "--tsv"] => {
            return check::audit(&task(id, false)?, args.len() == 3)
        }
        _ => return Err(io::Error::other(HELP)),
    }
    Ok(true)
}
fn main() -> ExitCode {
    let args: Vec<_> = env::args().skip(1).collect();
    match run(&args.iter().map(String::as_str).collect::<Vec<_>>()) {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprintln!("Cannot complete: {e}");
            ExitCode::from(2)
        }
    }
}
