use std::{
    env, fs,
    path::PathBuf,
    process::Command,
    sync::atomic::{AtomicUsize, Ordering},
};
struct TestDir(PathBuf);
impl TestDir {
    fn init() -> Self {
        static NEXT: AtomicUsize = AtomicUsize::new(0);
        let p = env::temp_dir().join(format!(
            "pbi-team-test-{}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir(&p).unwrap();
        let d = Self(p);
        d.run("new BI-1", 0);
        d
    }
    fn run(&self, cmd: &str, code: i32) -> String {
        let out = Command::new(env!("CARGO_BIN_EXE_pbi-team"))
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
        for name in ["design.md", "request.md", "reference.md", "delivery.md"] {
            self.write(name, &format!("ONLY-{name}"))
        }
        for i in 4..=5 {
            self.write(&format!("GF-0{i}-expected.md"), "r1\nIndependent result")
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
        .contains("A=2 B=2 distinct total=3 | claim 103 lines 4, 5"))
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
    for (i, allowed) in [
        (1, "design"),
        (2, "request design"),
        (3, "design"),
        (4, "reference"),
        (5, "request"),
    ] {
        let text = d.run(&format!("packet BI-1 GF-0{i}"), 0);
        for name in ["design", "request", "reference", "delivery"] {
            assert_eq!(
                text.contains(&format!("ONLY-{name}.md")),
                allowed.contains(name)
            )
        }
        assert!(!text.contains("Independent result"));
    }
    d.run("packet BI-1 GF-03 --reveal", 2);
}
#[test]
fn reveals_require_matching_prediction() {
    let d = TestDir::init();
    d.complete();
    for i in [4, 5] {
        let cmd = format!("packet BI-1 GF-0{i} --reveal");
        let text = d.run(&cmd, 0);
        assert!(text.contains("Independent result") && text.contains("ONLY-delivery"));
        let file = format!("GF-0{i}-expected.md");
        d.write(&file, "r0\nEarlier");
        assert!(d.run(&cmd, 2).is_empty());
        fs::remove_file(d.path(&file)).unwrap();
        d.run(&cmd, 2);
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
#[cfg(unix)]
#[test]
fn refuse_linked_input() {
    let d = TestDir::init();
    d.complete();
    fs::remove_file(d.path("design.md")).unwrap();
    std::os::unix::fs::symlink("delivery.md", d.path("design.md")).unwrap();
    d.run("packet BI-1 GF-01", 2);
}
