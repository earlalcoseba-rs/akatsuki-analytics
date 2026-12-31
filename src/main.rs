use std::{
    collections::BTreeSet,
    env, fs, io,
    path::{Path, PathBuf},
    process::ExitCode,
};
mod check;

const HELP: &str = concat!(
    "akatsuki-analytics ",
    env!("CARGO_PKG_VERSION"),
    " | run from the kit folder
  demo
  new TASK-ID
  packet TASK-ID GF-01|GF-02|GF-03|GF-04|GF-05 [--reveal]
  check TASK-ID [--tsv]    structural audit for the full G0-G5 route
Only new writes files. A structural check cannot grant approval or release."
);
const KIT: &str = include_str!("../templates/task/kit.txt");
const STAGES: [&str; 5] = ["GF-01", "GF-02", "GF-03", "GF-04", "GF-05"];
macro_rules! templates {
    ($($name:literal),+) => { &[$(($name,include_str!(concat!("../templates/task/",$name)))),+] }
}
const FILES: &[(&str, &str)] = templates!(
    "author.txt",
    "revision.txt",
    "kit.txt",
    "kit-revision.txt",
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
    safe_dir(base)
        .map_err(|e| io::Error::new(e.kind(), format!("work: {e}. Run from the kit folder")))?;
    let folder = base.join(id);
    if create {
        fs::create_dir(&folder)?;
        for (file, content) in FILES {
            fs::write(folder.join(file), content)?
        }
    }
    safe_dir(&folder).map_err(|e| {
        io::Error::new(
            e.kind(),
            format!(
                "{}: {e}. Run from the kit folder, or create the task with new",
                folder.display()
            ),
        )
    })?;
    Ok(folder)
}
/// Windows PowerShell 5.1 writes UTF-16 when text is redirected to a file.
fn decode(bytes: Vec<u8>) -> io::Result<String> {
    let bad = || io::Error::other("expected UTF-8 text. Save the file again as UTF-8");
    let wide = |join: fn([u8; 2]) -> u16| {
        let pairs = bytes[2..].chunks_exact(2);
        if !pairs.remainder().is_empty() {
            return Err(bad());
        }
        let units: Vec<u16> = pairs.map(|p| join([p[0], p[1]])).collect();
        String::from_utf16(&units).map_err(|_| bad())
    };
    match bytes.get(..2) {
        Some([0xff, 0xfe]) => wide(u16::from_le_bytes),
        Some([0xfe, 0xff]) => wide(u16::from_be_bytes),
        _ => String::from_utf8(bytes).map_err(|_| bad()),
    }
}
fn read(dir: &Path, name: &str) -> io::Result<String> {
    let path = dir.join(name);
    let load = || {
        let meta = fs::symlink_metadata(&path)?;
        if !meta.is_file() || meta.len() > 4_194_304 {
            return Err(io::Error::other("expected a regular text file up to 4 MiB"));
        }
        Ok(decode(fs::read(&path)?)?
            .trim_start_matches('\u{feff}')
            .replace("\r\n", "\n"))
    };
    load().map_err(|e| io::Error::new(e.kind(), format!("{name}: {e}")))
}
/// Template fields look like [[text]]. Power Query also uses double brackets, as in Source[[A],[B]].
fn placeholder(s: &str) -> bool {
    s.match_indices("[[").any(|(at, _)| {
        let before = &s[..at];
        // A step name can be quoted, as in #"Changed Type"[[A]].
        let step = before
            .strip_suffix('"')
            .and_then(|b| b.rfind('"').map(|q| b[..q].ends_with('#')))
            .unwrap_or(false);
        let code = step || before.ends_with(|c: char| c.is_alphanumeric() || c == ')' || c == '}');
        let columns = s[at + 2..].split_once(']').is_some_and(|(name, rest)| {
            !name.contains(['[', '\n'])
                && rest
                    .trim_start()
                    .strip_prefix(',')
                    .is_some_and(|r| r.trim_start().starts_with('['))
        });
        !code && !columns
    })
}
fn filled(s: &str) -> bool {
    !s.trim().is_empty()
        && !placeholder(s)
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
fn commit_id(s: &str) -> bool {
    s.len() == 40 && s.bytes().all(|c| c.is_ascii_hexdigit()) && s != "0".repeat(40)
}
fn binding(stage: &str, commit: &str) -> String {
    format!("{stage} | kit {commit} | instructions {}", KIT.trim())
}
fn expectation(dir: &Path, stage: &str, revision: &str, commit: &str) -> io::Result<String> {
    let file = format!("{stage}-expected.md");
    let s = ready(dir, &file)?;
    let mut lines = s.lines();
    if lines.next() != Some(revision)
        || lines.next() != Some(binding(stage, commit).as_str())
        || !lines.any(filled)
    {
        return Err(io::Error::other(format!(
            "{file} needs the two exact header lines from the initial packet and a frozen assessment"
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
    let source = ready(dir, "kit-revision.txt")?;
    let commit = source.trim();
    if !commit_id(commit) || ready(dir, "kit.txt")?.trim() != KIT.trim() {
        return Err(io::Error::other(
            "check kit-revision.txt and kit.txt against the pinned source before sharing",
        ));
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
    let identity = binding(stage, commit);
    let mut out = format!(
        "{}\n# Assigned review {identity} | revision {rev}\n",
        include_str!("../hosts/goldfish.txt").replace("\r\n", "\n")
    );
    if reveal {
        out.push_str(&format!(
            "\n## Stage two | frozen independent assessment\n{}\n",
            expectation(dir, stage, rev, commit)?
        ));
    } else if matches!(stage, "GF-04" | "GF-05") {
        out.push_str(&format!(
            "\nStage one only. Copy these first two lines, add your assessment and stop.\n{rev}\n{identity}\n"
        ));
    }
    for file in files {
        out.push_str(&format!("\n## Input {file}\n{}\n", ready(dir, file)?))
    }
    Ok(out)
}
fn summarize(rows: &str) -> io::Result<([usize; 3], Vec<&str>)> {
    let mut sets = [BTreeSet::new(), BTreeSet::new(), BTreeSet::new()];
    let mut detail = vec![];
    for row in rows.lines().skip(1) {
        let parts: Vec<_> = row.split('\t').collect();
        let [line, id, cat] = parts.as_slice() else {
            return Err(io::Error::other("invalid fixture"));
        };
        let category = match *cat {
            "A" => 0,
            "B" => 1,
            _ => return Err(io::Error::other("unknown category")),
        };
        if id.trim().is_empty() {
            continue;
        }
        sets[category].insert(*id);
        sets[2].insert(*id);
        if *id == "103" {
            detail.push(*line)
        }
    }
    Ok((sets.map(|s| s.len()), detail))
}
fn demo() -> io::Result<()> {
    let (counts, detail) = summarize(include_str!("../examples/claims.tsv"))?;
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
    let args: Vec<_> = env::args_os()
        .skip(1)
        .map(|a| a.to_string_lossy().into_owned())
        .collect();
    match run(&args.iter().map(String::as_str).collect::<Vec<_>>()) {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprintln!("Cannot complete: {e}");
            ExitCode::from(2)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn counts_and_line_detail_change_independently() {
        let rows = include_str!("../examples/claims.tsv").trim_end();
        let disjoint = rows.replace("2\t101\tB", "2\t104\tB");
        let blanks = format!("{rows}\n6\t\tB\n7\t   \tA");
        let lost = rows.strip_suffix("\n5\t103\tB").unwrap();
        let repeated = format!("{rows}\n6\t103\tB");
        let added = format!("{rows}\n6\t104\tB");
        for (input, counts, lines) in [
            (rows, [2, 2, 3], vec!["4", "5"]),
            (&disjoint, [2, 2, 4], vec!["4", "5"]),
            (&blanks, [2, 2, 3], vec!["4", "5"]),
            (lost, [2, 2, 3], vec!["4"]),
            (&repeated, [2, 2, 3], vec!["4", "5", "6"]),
            (&added, [2, 3, 4], vec!["4", "5"]),
        ] {
            assert_eq!(summarize(input).unwrap(), (counts, lines));
        }
    }
}
