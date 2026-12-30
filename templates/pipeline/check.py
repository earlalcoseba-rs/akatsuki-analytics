"""Check a PBIP repository before merge or deployment. Python 3.9 or later, standard library only.

python pipeline/check.py                     structure and settings
python pipeline/check.py --base origin/main  also compare with that version
Exit 0 means the checks passed. It does not prove that any number is right.
"""
import argparse
import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

TARGETS = ("development", "production")
LOCAL_FILES = re.compile(r"(^|/)\.pbi/(cache\.abf|localSettings\.json|unappliedChanges\.json)$|\.(abf|pbix|pbit)$", re.I)
# A build variable such as $(Name), ${{ name }} or $NAME is not a secret.
KEY = r"(password|pwd|accountkey|sharedaccesskey|client_?secret)\\?[\"']?\s*[=:]\s*\\?[\"']?(?![\w.]+\()(?!\$[({\[]|\$env:|%s)[^\s;\"']{4,}|[?&]sig=[\w%%+/-]{20,}"
SECRETS = re.compile(KEY % r"(?-i:\$[A-Z_][A-Z0-9_]*\b)", re.I)
# Pipeline files hold scripts, where a value that starts with one variable, such as $cred.Password, is normal.
YAML_SECRETS = re.compile(KEY % r"\$\w+\b(?!\$)", re.I)
# SQL compares and assigns columns with that name, so only quoted text counts there.
SQL_SECRETS = re.compile(r"(password|pwd|secret)\s*=\s*N?'(?!\$[({]|\{\{)[^']{4,}'|[?&]sig=[\w%+/-]{20,}", re.I)
CONFLICT = re.compile(r"^(<{7} |>{7} )")
TEXT = (".tmdl", ".json", ".pbir", ".pbism", ".bim", ".yml", ".yaml", ".platform", ".pq", ".m", ".sql", ".env")
UNREADABLE = (ValueError, KeyError, TypeError, AttributeError)


def git(root, *args):
    done = subprocess.run(["git", "-C", str(root), *args], capture_output=True)
    if done.returncode:
        raise SystemExit(f"git {' '.join(args)} failed: {done.stderr.decode(errors='replace').strip()}")
    return done.stdout.decode("utf-8", errors="replace")


def name(text):
    text = text.strip()
    if text.startswith("'"):
        found = re.match(r"'((?:[^']|'')*)'", text)
        return found.group(1).replace("''", "'") if found else text
    return re.split(r"[\s=:]", text, maxsplit=1)[0]


def objects(path, text):
    """Names other people may depend on, counted so that a repeated name cannot hide a removal."""
    text = text.lstrip("\ufeff")
    out = Counter()
    # Two models may share a table name such as Date.
    model = path.split(".SemanticModel/")[0].rsplit("/", 1)[-1]
    if path.endswith(".tmdl"):
        parent = ""
        for block in re.split(r"(?m)^(?=\S)", text):
            if re.match(r"relationship\s", block):
                ends = dict(re.findall(r"(?m)^[ \t]+(fromColumn|toColumn|isActive):\s*(.+?)\s*$", block))
                kind = "inactive relationship" if ends.get("isActive", "").lower() == "false" else "relationship"
                out[f"{kind} {model}/{ends.get('fromColumn')} to {ends.get('toColumn')}"] += 1
        for line in text.splitlines():
            found = re.match(r"^(\t| {4}| {2})?(table|role|measure|column|tablePermission)\s+(.+)$", line)
            if not found:
                continue
            indent, kind, rest = found.groups()
            if not indent and kind in ("table", "role"):
                parent = f"{model}/{name(rest)}"
                out[f"{kind} {parent}"] += 1
            elif indent and parent and kind in ("measure", "column"):
                out[f"{kind} {parent}[{name(rest)}]"] += 1
            elif indent and parent and kind == "tablePermission":
                out[f"row filter {parent}[{name(rest)}]"] += 1
    elif path.endswith("model.bim"):
        data = json.loads(text).get("model", {})
        for role in data.get("roles", []):
            out[f"role {model}/{role['name']}"] += 1
            for item in role.get("tablePermissions", []):
                out[f"row filter {model}/{role['name']}[{item['name']}]"] += 1
        for link in data.get("relationships", []):
            kind = "inactive relationship" if link.get("isActive") is False else "relationship"
            out[f"{kind} {model}/{link.get('fromTable')}.{link.get('fromColumn')} to {link.get('toTable')}.{link.get('toColumn')}"] += 1
        for table in data.get("tables", []):
            out[f"table {model}/{table['name']}"] += 1
            for kind in ("measure", "column"):
                for item in table.get(kind + "s", []):
                    out[f"{kind} {model}/{table['name']}[{item['name']}]"] += 1
    elif re.search(r"\.Report/definition/pages/[^/]+/page\.json$", path):
        report = path.split(".Report/")[0].rsplit("/", 1)[-1]
        out[f"page {report}[{json.loads(text).get('displayName', path)}]"] += 1
    elif path.endswith(".Report/report.json"):
        report = path.split(".Report/")[0].rsplit("/", 1)[-1]
        for page in json.loads(text).get("sections", []):
            out[f"page {report}[{page.get('displayName', page.get('name'))}]"] += 1
    return out


def relevant(path):
    return path.endswith((".tmdl", "model.bim", "/page.json", ".Report/report.json"))


def scalar(value):
    value = value.strip()
    if value[:1] == "'":
        return value[1:].split("' #")[0].rstrip().rstrip("'").replace("''", "'")
    if value[:1] == '"':
        return re.sub(r'\\(["\\])', r"\1", re.sub(r'"\s*(#.*)?$', "", value[1:]))
    value = re.split(r"(?:^|\s)#", value)[0].strip()
    return "" if value.lower() in ("null", "~") else value


def settings(text, project):
    """Each setting needs a real value for every target. The deployment tool skips a missing one with only a log line.

    Only the layout of the starter file is accepted. A line this check cannot read is a problem, never a pass.
    """
    problems, lines, entries = [], text.splitlines(), 0
    for number, line in enumerate(lines, 1):
        where = f"parameter.yml:{number}"
        if not line.strip() or line.lstrip().startswith("#") or line.strip() == "---":
            continue
        # Plain "name: value" and "- value" lines only. YAML has other spellings that would hide a setting.
        plain = re.match(r"^ *(?:- +)?\w+:(?:\s+(.*))?$", line) or re.match(r"^ *- ([^:]*)$", line)
        if not plain or re.match(r"[|>&*!{]", plain.group(1) or ""):
            problems.append(f"{where} is written in a way this check cannot read. Follow the starter file")
            continue
        if "REPLACE_ME" in line.split(" #")[0]:
            problems.append(f"{where} still has REPLACE_ME")
        if re.match(r"^extend\b", line):
            problems.append(f"{where} uses extend, which this check cannot follow")
        found = re.match(r"^\s*(?:- +)?find_value:(.*)$", line)
        if found:
            value, regex = scalar(found.group(1)), False
            for later in lines[number:]:
                if re.match(r"^\s*- |^\S", later):
                    break
                regex = regex or bool(re.match(r"^\s*is_regex:\s*[\"']?true", later, re.I))
            try:
                used = value.startswith("$") or bool(value and (re.search(value, project) if regex else value in project))
            except re.error:
                used = False
            if not used:
                problems.append(f"{where} looks for text that is in no project file: {value}")
        named = re.search(r"\b(replace_value|connection_id)\b", line)
        if not named:
            continue
        entries += 1
        found = re.match(r"^(\s*)(replace_value|connection_id):\s*(#.*)?$", line)
        if not found:
            problems.append(f"{where} must list development and production on their own lines, as in the starter file")
            continue
        keys, last, depth = {}, None, None
        for later in lines[number:]:
            if not later.strip() or later.lstrip().startswith("#"):
                continue
            indent = len(later) - len(later.lstrip())
            if indent <= len(found.group(1)):
                break
            depth = indent if depth is None else depth
            if indent > depth:
                keys[last] = keys[last] or "nested"
                continue
            last, _, value = later.strip().partition(":")
            last = last.strip("\"' ")
            keys[last] = scalar(value)
        for target in TARGETS:
            if not (keys.get(target) or keys.get("_ALL_")):
                problems.append(f"{where} has no value for {target}")
        values = [keys.get(target) for target in TARGETS]
        if all(values) and values[0] == values[1] != "nested":
            problems.append(f"{where} uses the same value for both targets. Correct it, or remove an entry that is not needed")
    if not entries:
        problems.append("parameter.yml has no settings")
    return problems


def check(root, base=None):
    problems = []
    files = [f for f in git(root, "ls-files", "-z").split("\0") if f]
    now, seen, project, bound, ids = Counter(), 0, [], [], {}
    for f in files:
        if LOCAL_FILES.search(f):
            problems.append(f"{f} is a local or data file. Remove it from Git and add it to .gitignore")
            continue
        path = Path(root) / f
        if not f.endswith(TEXT) or not path.is_file():
            continue
        text = path.read_text(encoding="utf-8-sig", errors="replace")
        if ".SemanticModel/" in f or ".Report/" in f:
            project.append(text)
        secrets = SQL_SECRETS if f.endswith(".sql") else YAML_SECRETS if f.endswith((".yml", ".yaml")) else SECRETS
        for number, line in enumerate(text.splitlines(), 1):
            if secrets.search(line):
                problems.append(f"{f}:{number} looks like a password or key")
            if CONFLICT.match(line):
                problems.append(f"{f}:{number} still has a merge conflict marker")
        try:
            if relevant(f):
                now += objects(f, text)
            if f.endswith("/.platform"):
                key = json.loads(text).get("config", {}).get("logicalId", "").lower()
                # The export API uses the zero ID as a placeholder.
                if key.strip("0-") and key in ids:
                    problems.append(f"{f} has the same logicalId as {ids[key]}, so deployment would fail. Give a copied report or model its own ID")
                ids.setdefault(key, f)
            if f.endswith("definition.pbir"):
                seen += 1
                reference = json.loads(text).get("datasetReference", {})
                link = reference.get("byPath")
                if not link:
                    bound.append((f, json.dumps(reference.get("byConnection")), text))
                if link and not (path.parent / link["path"] / "definition.pbism").resolve().is_file():
                    problems.append(f"{f} points to a model that is not here: {link['path']}")
        except UNREADABLE as error:
            problems.append(f"{f} cannot be read: {error}")
        seen += f.endswith("definition.pbism")
        if f.endswith(("definition.pbism", "definition.pbir")) and not (path.parent / ".platform").is_file():
            problems.append(f"{path.parent.name} has no .platform file, so deployment would skip it. Save it again as PBIP")
    if not seen:
        problems.append("No PBIP report or model found. Save the project as PBIP and commit it")
    settings_file = Path(root) / "parameter.yml"
    replaced = []
    if settings_file.is_file():
        try:
            values = settings_file.read_text(encoding="utf-8-sig")
        except UnicodeDecodeError:
            values = ""
            problems.append("parameter.yml is not UTF-8 text. Save it again as UTF-8")
        problems += settings(values, "\n".join(project))
        # A filtered or pattern entry may skip the report, so only a plain one counts.
        for entry in re.split(r"(?m)^\s*- +(?=\w+:)", "\n".join(values.splitlines())):
            found = re.search(r"(?m)^\s*find_value:(.*)$", entry)
            if found and not re.search(r"(?m)^\s*(item_type|item_name|file_path|is_regex):", entry):
                live = re.search(r"(?m)^\s*[\"']?(?:production|_ALL_)[\"']?:(.*)$", entry)
                replaced.append((scalar(found.group(1)), scalar(live.group(1)) if live else ""))
    else:
        problems.append("parameter.yml is missing. Without it production may keep development connections")
    for f, connection, text in bound:
        # The deployment tool leaves this kind of link alone, so a test report could keep reading production.
        model = re.search(r"(?:semanticmodelid=|pbiModelDatabaseName\W+)([0-9a-f-]{36})", connection, re.I)
        # Apply the entries in order, as the tool does, and look at what production would get.
        after = text
        for old_value, new_value in replaced:
            if old_value and new_value:
                after = after.replace(old_value, new_value)
        if not model:
            problems.append(f"{f} is bound to a published model without a model ID. Save the report again in Power BI Desktop")
        elif model.group(1).lower() in after.lower():
            problems.append(f"{f} is bound to published model {model.group(1)}. Add a find_replace entry for that ID, without filters or patterns, giving the model of each target")
    if base:
        start = git(root, "merge-base", base, "HEAD").strip()
        old = Counter()
        for f in git(root, "ls-tree", "-r", "-z", "--name-only", start).split("\0"):
            if f and relevant(f):
                try:
                    old += objects(f, git(root, "show", f"{start}:{f}"))
                except UNREADABLE:
                    problems.append(f"{f} cannot be read at {start[:8]}. Compare it by hand")
        allowed_file = Path(root) / "pipeline/approved-removals.txt"
        allowed = []
        if allowed_file.is_file():
            allowed = [l.strip() for l in allowed_file.read_text(encoding="utf-8-sig").splitlines()]
        for item in sorted((old - now).keys()):
            if any(l == item or l.startswith(item + " #") for l in allowed):
                print(f"Approved removal: {item}. Also remove leftovers in the workspace by hand")
            else:
                problems.append(f"{item} was removed or renamed. Restore it, or list it in pipeline/approved-removals.txt")
    return problems


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=".")
    parser.add_argument("--base", help="branch or commit to compare with")
    options = parser.parse_args()
    found = check(options.root, options.base)
    for problem in found:
        print(f"FAIL {problem}")
    print(f"{len(found)} problem(s)")
    sys.exit(1 if found else 0)
