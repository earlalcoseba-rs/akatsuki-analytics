//! Checks that the published guides, versions, links and prompts agree with each other.
use std::{
    collections::BTreeSet,
    fs,
    path::{Path, PathBuf},
};
const SECTIONS: [&str; 5] = [
    "## Inputs and access",
    "## Procedure",
    "## Challenge and verification",
    "## Boundary",
    "## Handoff and limits",
];
fn root() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR"))
}
fn text(path: &str) -> String {
    fs::read_to_string(root().join(path))
        .unwrap_or_else(|e| panic!("{path}: {e}"))
        .replace("\r\n", "\n")
}
/// Everything in backticks. Callers pass text where only skill names belong.
fn quoted(s: &str) -> BTreeSet<String> {
    s.split('`').skip(1).step_by(2).map(String::from).collect()
}
fn section<'a>(s: &'a str, from: &str, to: &str) -> &'a str {
    let rest = s
        .split_once(from)
        .unwrap_or_else(|| panic!("missing {from}"))
        .1;
    rest.split_once(to).map_or(rest, |v| v.0)
}
fn skills() -> BTreeSet<String> {
    fs::read_dir(root().join(".agents/skills"))
        .unwrap()
        .map(|e| e.unwrap().file_name().into_string().unwrap())
        .collect()
}
#[test]
fn skills_are_discoverable_and_bounded() {
    let all = skills();
    let mut purposes = BTreeSet::new();
    for name in &all {
        let s = text(&format!(".agents/skills/{name}/SKILL.md"));
        let head = section(&s, "---\n", "\n---\n");
        let field = |key: &str| {
            head.lines()
                .find_map(|l| l.strip_prefix(key))
                .unwrap_or_else(|| panic!("{name}: missing {key}"))
                .trim()
                .to_string()
        };
        assert_eq!(&field("name:"), name, "folder and name differ");
        let purpose = field("description:");
        assert!(
            (1..=1024).contains(&purpose.chars().count()) && !purpose.contains(['<', '>']),
            "{name}: description length or characters"
        );
        // Plain YAML would misread these. Hosts then drop the skill.
        assert!(
            !purpose.contains(": ") && !purpose.contains(" #"),
            "{name}: quote or reword the description"
        );
        assert!(
            purposes.insert(purpose.clone()),
            "{name}: repeated description"
        );
        // Chat hosts read the handbook, which has no frontmatter.
        let body = s.splitn(3, "---\n").nth(2).unwrap();
        let opening = body
            .trim_start()
            .lines()
            .find(|l| !l.is_empty() && !l.starts_with('#'))
            .unwrap();
        assert!(
            opening.starts_with(&purpose),
            "{name}: opening differs from description"
        );
        let found: Vec<_> = body.lines().filter(|l| l.starts_with("## ")).collect();
        assert_eq!(found, SECTIONS, "{name}: sections");
        assert!(
            text("hosts/team.txt").contains(&format!("\n# {name} | ")),
            "{name}: handbook heading"
        );
        let owners = quoted(section(&s, "## Boundary\n", "\n## "));
        assert!(
            !owners.is_empty() && owners.is_subset(&all) && !owners.contains(name),
            "{name}: boundary names {owners:?}"
        );
    }
    let table = quoted(
        &section(
            &text("docs/architecture.md"),
            "### Selecting expertise",
            "\n## ",
        )
        .lines()
        .filter(|l| l.starts_with('|'))
        .collect::<String>(),
    );
    assert_eq!(table, all, "architecture section 5 and skill folders");
}
#[test]
fn release_version_agrees() {
    let full = env!("CARGO_PKG_VERSION");
    let short = full.rsplit_once('.').unwrap().0;
    for (file, expected) in [
        ("scripts/Handbook.ps1", format!("$kit=\"{full}+")),
        ("scripts/Handbook.ps1", format!("Field handbook v{short}'")),
        ("templates/task/kit.txt", format!("{full}+")),
        (
            ".github/workflows/verify.yml",
            format!("'[package v{full}]'"),
        ),
        (
            ".github/workflows/verify.yml",
            format!("gh release create v{full} "),
        ),
        (
            ".github/workflows/verify.yml",
            format!("Akatsuki Analytics v{full}\""),
        ),
        ("start/plugin.json", format!("\"version\": \"{short}.")),
        ("README.md", format!("# Akatsuki Analytics · v{short}\n")),
        ("docs/kit.md", format!("[Architecture v{short}]")),
        ("docs/kit.md", format!("For v{short}, extract")),
        ("docs/kit.md", format!("optional v{short} helper")),
        ("docs/architecture.md", format!("Architecture v{short}\n")),
        (
            "docs/architecture.md",
            format!("Reference design · v{short} "),
        ),
        (
            "docs/architecture.md",
            format!("PBI-ARCH / {short} / PUBLIC"),
        ),
        ("docs/review.md", format!("PBI-ARCH / {short} / PUBLIC")),
        ("docs/review.md", format!("To continue under {short},")),
    ] {
        assert!(text(file).contains(&expected), "{file} needs {expected}");
    }
}
#[test]
fn prompts_fit_the_smallest_host() {
    // Microsoft 365 Copilot Agent Builder accepts 8,000 characters of instructions.
    for file in ["hosts/elephant.txt", "hosts/goldfish.txt"] {
        // Count the file as checked out. Windows line endings would add to it.
        let n = fs::read_to_string(root().join(file))
            .unwrap()
            .chars()
            .count();
        assert!(n <= 8000, "{file} has {n} characters");
    }
    // Chat hosts read this whole file. The limit makes growth a decision, not an accident.
    let n = text("hosts/team.txt").len();
    assert!(n <= 92_000, "handbook budget exceeded: {n} bytes");
}
/// The first page and the ready-made skill must stay short enough to follow without thinking.
#[test]
fn starting_stays_effortless() {
    let readme = text("README.md");
    let words = readme.split_whitespace().count();
    assert!(
        words <= 400,
        "README has {words} words. Move detail to docs/kit.md"
    );
    let first = section(&readme, "## Summon the team in Claude", "\n## ");
    let steps = first
        .lines()
        .filter(|l| l.starts_with(|c: char| c.is_ascii_digit()))
        .count();
    assert!(steps <= 3, "{steps} steps before the first result");
    assert!(
        first.contains("`earlalcoseba-rs/akatsuki-analytics`")
            && first.contains("raw/main/start/kuchiyose-no-jutsu.zip")
            && first.contains("/kuchiyose-no-jutsu")
    );
    assert!(root().join("start/kuchiyose-no-jutsu.zip").is_file());
    // Claude finds the plugin through this file.
    let source = "plugins/akatsuki-analytics";
    assert!(text(".claude-plugin/marketplace.json").contains(&format!("\"./{source}\"")));
    assert!(root()
        .join(source)
        .join(".claude-plugin/plugin.json")
        .is_file());
    let skill = text("start/SKILL.md");
    let head = section(&skill, "---\n", "\n---\n");
    assert!(head.contains("name: kuchiyose-no-jutsu\n"));
    let purpose = head.split_once("description: ").unwrap().1;
    assert!(purpose.chars().count() <= 1024 && !purpose.contains(['<', '>', ':']));
    assert!(skill.contains("## Always ask first"));
    let mut commands = BTreeSet::new();
    for entry in fs::read_dir(root().join("start/commands")).unwrap() {
        let file = entry.unwrap().file_name().into_string().unwrap();
        let name = file.strip_suffix(".md").unwrap().to_string();
        let body = text(&format!("start/commands/{file}"));
        let head = section(&body, "---\n", "\n---\n");
        assert!(head.contains(&format!("name: {name}\n")), "{name}: name");
        let purpose = head.split_once("description: ").unwrap().1;
        assert!(
            purpose.chars().count() <= 1024 && !purpose.contains(['<', '>', ':']),
            "{name}: description"
        );
        for page in ["README.md", "docs/hosts.md", "start/SKILL.md"] {
            assert!(
                text(page).contains(&format!("/{name}")),
                "{page} omits {name}"
            );
        }
        commands.insert(name);
    }
    assert_eq!(commands.len(), 1);
    let save = text("start/commands/aa-save-changes.md");
    // The save command names these headings for a copy that arrives without the template.
    let headings: Vec<String> = text("templates/handoff.md")
        .lines()
        .filter_map(|l| l.strip_prefix("## ").map(String::from))
        .collect();
    assert_eq!(headings.len(), 8);
    assert!(headings.iter().all(|h| save.contains(h.as_str())));
}
/// Earlier names must not come back. Assembled here so this file does not match itself.
#[test]
fn only_the_current_name_is_used() {
    let old = [
        ["power-bi-dev", "-team"].concat(),
        ["power bi development", " team"].concat(),
        ["power bi dev", " team"].concat(),
        ["pbi", "-team"].concat(),
        ["start", "-team"].concat(),
    ];
    let mut files = vec![];
    markdown(root(), &mut files);
    for name in [
        "Cargo.toml",
        "Start.cmd",
        ".github/workflows/verify.yml",
        "hosts/elephant.txt",
        "hosts/goldfish.txt",
        "hosts/team.txt",
        "docs/images/banner.svg",
        "docs/images/download.svg",
        "scripts/Catalog.ps1",
        "scripts/Connect.ps1",
        "scripts/Handbook.ps1",
        "scripts/Package.ps1",
        "scripts/Setup.ps1",
        "src/main.rs",
        "start/plugin.json",
        ".claude-plugin/marketplace.json",
        "templates/pipeline/deploy.py",
        "tests/cli.rs",
        "tests/setup.ps1",
    ] {
        files.push(root().join(name));
    }
    for file in files {
        let s = fs::read_to_string(&file).unwrap().to_lowercase();
        for name in &old {
            assert!(!s.contains(name), "{} still says {name}", file.display());
        }
    }
}
/// The anchor GitHub gives a heading.
fn slug(heading: &str) -> String {
    heading
        .trim_start_matches('#')
        .trim()
        .to_lowercase()
        .chars()
        .filter(|c| c.is_alphanumeric() || matches!(c, ' ' | '-' | '_'))
        .map(|c| if c == ' ' { '-' } else { c })
        .collect()
}
fn markdown(dir: &Path, out: &mut Vec<PathBuf>) {
    for e in fs::read_dir(dir).unwrap() {
        let p = e.unwrap().path();
        let name = p.file_name().unwrap().to_string_lossy().into_owned();
        if p.is_dir() {
            if !["target", "work", "dist", ".git", ".local", "plugins"].contains(&name.as_str()) {
                markdown(&p, out)
            }
        } else if name.ends_with(".md") {
            out.push(p)
        }
    }
}
#[test]
fn relative_links_resolve() {
    let mut files = vec![];
    markdown(root(), &mut files);
    let mut checked = 0;
    for file in files {
        let s = fs::read_to_string(&file).unwrap();
        for link in s.split("](").skip(1).map(|v| v.split(')').next().unwrap()) {
            let path = link.split('#').next().unwrap();
            if path.contains(':') {
                continue;
            }
            checked += 1;
            let target = if path.is_empty() {
                file.clone()
            } else {
                file.parent().unwrap().join(path)
            };
            assert!(target.exists(), "{}: broken link {link}", file.display());
            if let (Some((_, anchor)), true) = (link.split_once('#'), target.is_file()) {
                let known = fs::read_to_string(&target)
                    .unwrap()
                    .lines()
                    .filter(|l| l.starts_with('#'))
                    .any(|l| slug(l) == anchor);
                assert!(known, "{}: broken anchor {link}", file.display());
            }
        }
    }
    assert!(checked > 20, "link scan found only {checked}");
}
