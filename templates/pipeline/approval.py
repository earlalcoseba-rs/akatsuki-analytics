"""Stop a production run unless the platform will ask a person first. Standard library only.

An environment that nobody configured has no approver, so a run would go straight to production.
Any doubt, including a refused request, stops the run.
"""
import json
import os
import sys
import urllib.parse
import urllib.request


def get(url, token):
    request = urllib.request.Request(url, headers={"Authorization": f"Bearer {token}", "Accept": "application/json"})
    with urllib.request.urlopen(request, timeout=30) as reply:
        return json.load(reply)


def github(env, name):
    data = get(f"{env['GITHUB_API_URL']}/repos/{env['GITHUB_REPOSITORY']}/environments/{urllib.parse.quote(name)}", env["TOKEN"])
    return any(r.get("type") == "required_reviewers" and r.get("reviewers") for r in data.get("protection_rules", []))


def azure(env, name):
    base = f"{env['SYSTEM_COLLECTIONURI'].rstrip('/')}/{urllib.parse.quote(env['SYSTEM_TEAMPROJECT'])}/_apis/pipelines"
    found = get(f"{base}/environments?name={urllib.parse.quote(name)}&api-version=7.1", env["TOKEN"])["value"]
    ids = [e["id"] for e in found if e["name"].lower() == name.lower()]
    if len(ids) != 1:
        return False
    checks = get(f"{base}/checks/configurations?resourceType=environment&resourceId={ids[0]}&$expand=settings&api-version=7.1-preview.1", env["TOKEN"])["value"]
    return any(c.get("type", {}).get("name") == "Approval" and not c.get("isDisabled") and c.get("settings", {}).get("approvers") for c in checks)


def main(platform, name, env=os.environ):
    try:
        ok = {"github": github, "azure": azure}[platform](env, name)
        reason = "no required approver is set"
    except Exception as error:  # Fail closed whatever went wrong.
        ok, reason = False, f"the approval setting could not be read ({type(error).__name__}: {error})"
    if not ok:
        print(f"STOP Environment '{name}': {reason}. Nothing was deployed. See docs/delivery.md, or publish by hand.")
        return 1
    print(f"Environment '{name}' asks a person before deployment.")
    return 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:3]))
