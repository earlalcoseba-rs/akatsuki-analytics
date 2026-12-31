use std::{
    env, fs,
    path::PathBuf,
    process::Command,
    sync::atomic::{AtomicUsize, Ordering},
};
const COMMIT: &str = "1234567890abcdef1234567890abcdef12345678";
const KIT: &str = include_str!("../templates/task/kit.txt");

fn identity(i: u8) -> String {
    format!("GF-0{i} | kit {COMMIT} | instructions {}", KIT.trim())
}
fn heading(i: u8) -> String {
    let guide = include_str!("../hosts/goldfish.txt").replace("\r\n", "\n");
    format!("{guide}\n# Assigned review {} | revision r1\n", identity(i))
}
struct TestDir(PathBuf);
impl TestDir {
    fn init() -> Self {
        static NEXT: AtomicUsize = AtomicUsize::new(0);
        let p = env::temp_dir().join(format!(
            "akatsuki-analytics-test-{}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir(&p).unwrap();
        let d = Self(p);
        d.run("new BI-1", 0);
        d
    }
    fn run(&self, cmd: &str, code: i32) -> String {
        let out = Command::new(env!("CARGO_BIN_EXE_akatsuki-analytics"))
            .args(cmd.split_whitespace())
            .current_dir(&self.0)
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(code), "{cmd} {out:?}");
        String::from_utf8(out.stdout).unwrap()
    }
    fn path(&self, file: &str) -> PathBuf {
        self.0.join("work/BI-1").join(file)
    }
    fn write(&self, file: &str, data: &str) {
        fs::write(self.path(file), data).unwrap()
    }
    fn replace(&self, file: &str, from: &str, to: &str) {
        let old = fs::read_to_string(self.path(file)).unwrap();
        assert!(old.contains(from));
        self.write(file, &old.replacen(from, to, 1))
    }
    fn rows(&self, file: &str, rows: &str) {
        let old = fs::read_to_string(self.path(file)).unwrap();
        self.write(file, &format!("{}\n{rows}", old.lines().next().unwrap()))
    }
    fn complete(&self) {
        self.write("author.txt", "dev");
        self.write("kit-revision.txt", COMMIT);
        for name in ["design.md", "request.md", "reference.md", "delivery.md"] {
            self.write(name, &format!("ONLY-{name}"))
        }
        for i in 4..=5 {
            let prediction = format!("r1\n{}\nPrediction {i}\nObserved later", identity(i));
            self.write(&format!("GF-0{i}-expected.md"), &prediction)
        }
        self.rows("requirements.tsv","BI-0001\tr1\tS1\tROOT\tReport\tReport SHALL count keys\tAvoid duplicates\tOwner\tApproved\tThree\tTest\tMeasure\tT1\t3\t3\tE1\tPASS\n");
        self.rows(
            "reviews.tsv",
            &(1..=5)
                .map(|i| format!("GF-0{i}\tr1\trev{i}\tClean session\tRecord{i}\tPASS\n"))
                .collect::<String>(),
        );
        self.rows(
            "gates.tsv",
            &(0..=5)
                .map(|i| format!("G{i}\tLead\tr1\tPASS\tDoc{i}\tChecked\tContinue\n"))
                .collect::<String>(),
        );
        self.rows(
            "capabilities.tsv",
            "dev\tuser\tfixture\tlocal\tread\ttime\tVERIFIED\tE1\tlocal only\n",
        );
    }
}
impl Drop for TestDir {
    fn drop(&mut self) {
        fs::remove_dir_all(&self.0).unwrap()
    }
}
#[test]
fn distinct_demo() {
    assert!(TestDir::init()
        .run("demo", 0)
        .contains("A=2 B=2 distinct total=3 | order 103 lines 4, 5"))
}
#[test]
fn create_is_safe() {
    let d = TestDir::init();
    d.run("new ../BI-2", 2);
    d.run("new BI-1", 2);
    d.run("check BI-1", 1);
    d.run("packet BI-1 GF-01", 2);
}
#[test]
fn packets_exclude_unrelated_material() {
    let d = TestDir::init();
    d.complete();
    d.write("lessons.md", "PRIVATE PROJECT NOTE");
    for (i, allowed) in [
        (1, "design"),
        (2, "request design"),
        (3, "design"),
        (4, "reference"),
        (5, "request"),
    ] {
        let cmd = format!("packet BI-1 GF-0{i}");
        let mut expected = heading(i);
        if i >= 4 {
            let id = identity(i);
            expected.push_str(&format!(
                "\nStage one only. Copy these first two lines, add your assessment and stop.\nr1\n{id}\n"
            ));
        } else {
            assert!(d.run(&format!("{cmd} --reveal"), 2).is_empty());
        }
        for name in allowed.split_whitespace() {
            expected.push_str(&format!("\n## Input {name}.md\nONLY-{name}.md\n"));
        }
        assert_eq!(d.run(&cmd, 0), expected);
    }
}
#[test]
fn reveals_require_matching_prediction() {
    let d = TestDir::init();
    d.complete();
    for i in [4, 5] {
        let cmd = format!("packet BI-1 GF-0{i} --reveal");
        let file = format!("GF-0{i}-expected.md");
        let id = identity(i);
        let expected = format!(
            "{}\n## Stage two | frozen independent assessment\nr1\n{id}\nPrediction {i}\nObserved later\n\n## Input delivery.md\nONLY-delivery.md\n",
            heading(i)
        );
        assert_eq!(d.run(&cmd, 0), expected);
        for body in ["", "r1", "r1\n", "r1\n  "] {
            d.write(&file, body);
            assert!(d.run(&cmd, 2).is_empty());
        }
        for body in [
            "",
            " \t\n ",
            " TODO ",
            "[[assessment]]",
            "TODO\nTODO",
            "TBD\n \n PENDING ",
        ] {
            d.write(&file, &format!("r1\n{id}\n{body}"));
            assert!(d.run(&cmd, 2).is_empty());
        }
        for prefix in [
            format!("r0\n{id}"),
            format!("r1\n{}", identity(9 - i)),
            format!("r1\n{}", id.replace(KIT.trim(), "old")),
        ] {
            d.write(&file, &format!("{prefix}\nWrong assessment"));
            assert!(d.run(&cmd, 2).is_empty());
        }
        fs::remove_file(d.path(&file)).unwrap();
        assert!(d.run(&cmd, 2).is_empty());
    }
}
#[test]
fn kit_identity_is_separate_from_the_work_revision() {
    let d = TestDir::init();
    d.complete();
    for bad in ["main", "unknown", "bad", &"0".repeat(40)] {
        d.write("kit-revision.txt", bad);
        assert!(d.run("packet BI-1 GF-01", 2).is_empty());
        d.run("check BI-1", 1);
    }
    d.write("kit-revision.txt", &"a".repeat(40));
    assert!(d.run("packet BI-1 GF-04 --reveal", 2).is_empty());
    assert!(d.run("packet BI-1 GF-05 --reveal", 2).is_empty());
    d.run("check BI-1", 1);
    d.write("kit-revision.txt", COMMIT);
    d.run("check BI-1", 0);
    d.write("kit.txt", "different instructions");
    assert!(d.run("packet BI-1 GF-01", 2).is_empty());
    d.run("check BI-1", 1);
}
#[test]
fn malformed_headers_keep_five_diagnostic_columns() {
    let d = TestDir::init();
    d.complete();
    for file in ["requirements.tsv", "reviews.tsv", "capabilities.tsv"] {
        d.write(file, "invalid\theader\n");
    }
    let output = d.run("check BI-1 --tsv", 1);
    assert_eq!(output.lines().count(), 4);
    assert!(output.contains("requirements.tsv\t1\tid revision source parent"));
    for row in output.lines() {
        assert_eq!(row.split('\t').count(), 5, "{row}");
    }
}
#[test]
fn audit_checks_links_regressions_and_revision() {
    let d = TestDir::init();
    d.complete();
    d.run("check BI-1", 0);
    d.replace("requirements.tsv", "ROOT", "BAD-0002");
    assert!(d
        .run("check BI-1 --tsv", 1)
        .contains("requirements.tsv\t2\tdifferent existing parent ID or ROOT\tBAD-0002"));
    d.replace("requirements.tsv", "BAD-0002", "ROOT");
    d.run("check BI-1", 0);
    d.replace("reviews.tsv", "rev2", "DEV");
    d.run("check BI-1", 1);
    d.replace("reviews.tsv", "DEV", "rev1");
    d.run("check BI-1", 1);
    d.replace("reviews.tsv", "rev1", "rev2");
    d.run("check BI-1", 0);
    d.replace("reviews.tsv", "r1", "r0");
    d.run("check BI-1", 1);
    d.replace("reviews.tsv", "r0", "r1");
    d.replace("gates.tsv", "G5", "G4");
    d.run("check BI-1", 1);
}
#[test]
fn audit_fails_on_incomplete_records() {
    let d = TestDir::init();
    d.complete();
    d.replace("capabilities.tsv", "VERIFIED", "UNVERIFIED");
    d.run("check BI-1", 1);
    d.replace("capabilities.tsv", "UNVERIFIED", "VERIFIED");
    d.replace("requirements.tsv", "PASS", "BLOCKED");
    d.run("check BI-1", 1);
    d.rows("requirements.tsv", "");
    d.run("check BI-1", 1);
    fs::remove_file(d.path("gates.tsv")).unwrap();
    d.run("check BI-1", 2);
}
#[test]
fn accepts_power_query_brackets_and_powershell_text_files() {
    let d = TestDir::init();
    d.complete();
    d.write(
        "design.md",
        "Keep Source[[Name],[Data]], Source{0}[[Data]] and #\"Changed Type\"[[A]].",
    );
    d.run("packet BI-1 GF-01", 0);
    for text in [
        "Owner: [[name]]",
        "_[[name]]_",
        "\"[[name]]\"",
        "half edited [[name\nSource[[A],[B]]",
    ] {
        d.write("design.md", text);
        d.run("packet BI-1 GF-01", 2);
    }
    d.write("design.md", "done");
    for big in [false, true] {
        let bytes: Vec<u8> = "\u{feff}dev\r\n"
            .encode_utf16()
            .flat_map(|u| {
                if big {
                    u.to_be_bytes()
                } else {
                    u.to_le_bytes()
                }
            })
            .collect();
        fs::write(d.path("author.txt"), &bytes).unwrap();
        d.run("check BI-1", 0);
        fs::write(d.path("author.txt"), &bytes[..bytes.len() - 1]).unwrap();
        d.run("check BI-1", 2);
    }
}
#[test]
fn circular_parents_are_reported() {
    let d = TestDir::init();
    d.complete();
    let row = |id: &str, parent: &str| {
        format!("{id}\tr1\tS1\t{parent}\tReport\tReport SHALL count keys\tWhy\tOwner\tApproved\tThree\tTest\tMeasure\tT1\t3\t3\tE1\tPASS\n")
    };
    d.rows(
        "requirements.tsv",
        &(row("BI-0001", "ROOT") + &row("BI-0002", "BI-0001") + &row("BI-0003", "BI-0002")),
    );
    d.run("check BI-1", 0);
    d.rows(
        "requirements.tsv",
        &(row("BI-0001", "BI-0002") + &row("BI-0002", "BI-0001")),
    );
    assert!(d.run("check BI-1", 1).contains("ends at ROOT"));
}
#[cfg(unix)]
#[test]
fn unreadable_arguments_and_missing_tasks_explain_themselves() {
    use std::os::unix::ffi::OsStrExt;
    let d = TestDir::init();
    for (id, part) in [
        (&b"BI-\xff"[..], "alphanumeric task ID"),
        (b"BI-9", "work/BI-9"),
    ] {
        let out = Command::new(env!("CARGO_BIN_EXE_akatsuki-analytics"))
            .arg("check")
            .arg(std::ffi::OsStr::from_bytes(id))
            .current_dir(&d.0)
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(2));
        assert!(String::from_utf8(out.stderr).unwrap().contains(part));
    }
}
#[cfg(unix)]
#[test]
fn refuse_linked_input() {
    let d = TestDir::init();
    d.complete();
    fs::remove_file(d.path("design.md")).unwrap();
    std::os::unix::fs::symlink("delivery.md", d.path("design.md")).unwrap();
    d.run("packet BI-1 GF-01", 2);
}
