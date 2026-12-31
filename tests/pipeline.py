"""Offline checks of the starter pipeline with a synthetic PBIP project and a local web server."""
import contextlib
import http.server
import importlib.util
import io
import json
import re
import subprocess
import sys
import tempfile
import threading
import unittest
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent
STARTER = KIT / "templates/pipeline"
sys.dont_write_bytecode = True
sys.path.insert(0, str(STARTER))
import approval  # noqa: E402
import check  # noqa: E402

CONNECTION = "expression Server = \"dev-sql\"\n"
GOOD = "find_replace:\n  - find_value: dev-sql\n    replace_value:\n      development: dev-sql\n      production: prod-sql # live\n"
TABLE = "table 'Order Lines'\n\tmeasure 'Unique orders' = DISTINCTCOUNT('Order Lines'[OrderID])\n\t\tformatString: 0\n\tmeasure Rows = COUNTROWS('Order Lines')\n\tcolumn OrderID\n\t\tdataType: int64\n"


class Project(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.git("init", "-q", "-b", "main")
        self.put("Orders.SemanticModel/definition.pbism", "{}")
        self.put("Orders.SemanticModel/.platform", "{}")
        self.put("Orders.Report/.platform", "{}")
        self.put("Orders.SemanticModel/definition/expressions.tmdl", CONNECTION)
        self.put("Orders.SemanticModel/definition/tables/Order Lines.tmdl", TABLE)
        self.put("Orders.SemanticModel/definition/roles/Region.tmdl", "role 'Region managers'\n\tmodelPermission: read\n\ttablePermission 'Order Lines' = [Region] = \"A\"\n")
        self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {"byPath": {"path": "../Orders.SemanticModel"}}}))
        self.put("Orders.Report/definition/pages/p1/page.json", json.dumps({"displayName": "Overview"}))
        self.put("parameter.yml", GOOD)
        self.save()
        self.git("tag", "start")

    def git(self, *args):
        subprocess.run(["git", "-C", str(self.root), "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false", *args], check=True, capture_output=True)

    def put(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")

    def save(self):
        self.git("add", "-A", "-f")
        self.git("commit", "-q", "-m", "x", "--allow-empty")

    def problems(self, base="start"):
        self.save()
        with contextlib.redirect_stdout(io.StringIO()):
            return check.check(self.root, base)

    def only(self, part, base="start"):
        found = self.problems(base)
        self.assertEqual(len(found), 1, found)
        self.assertIn(part, found[0])

    def test_clean_project_passes(self):
        self.assertEqual(self.problems(), [])
        self.put("Orders.SemanticModel/definition/tables/New.tmdl", "table New\n\tcolumn A\n")
        self.assertEqual(self.problems(), [])

    def test_removals_and_renames_need_approval(self):
        table = "Orders.SemanticModel/definition/tables/Order Lines.tmdl"
        self.put(table, TABLE.replace("'Unique orders'", "'Distinct orders'"))
        self.only("measure Orders/Order Lines[Unique orders] was removed")
        self.put("pipeline/approved-removals.txt", "measure Orders/Order Lines[Unique orders] # agreed by owner\n")
        self.assertEqual(self.problems(), [])
        self.put(table, TABLE.replace("\tcolumn OrderID\n\t\tdataType: int64\n", ""))
        self.only("column Orders/Order Lines[OrderID]")

    def test_removed_page_role_and_table(self):
        for path, item in [("Orders.Report/definition/pages/p1/page.json", "page Orders[Overview]")]:
            text = (self.root / path).read_text()
            (self.root / path).unlink()
            self.only(item)
            self.put(path, text)
        (self.root / "Orders.SemanticModel/definition/tables/Order Lines.tmdl").unlink()
        self.assertEqual(len(self.problems()), 4)
        role = "Orders.SemanticModel/definition/roles/Region.tmdl"
        self.put("Orders.SemanticModel/definition/tables/Order Lines.tmdl", TABLE)
        self.put(role, "role 'Region managers'\n\tmodelPermission: read\n")
        self.only("row filter Orders/Region managers[Order Lines]")
        (self.root / role).unlink()
        self.assertEqual(len(self.problems()), 2)

    def test_byte_order_mark_and_repeated_names_do_not_hide_a_removal(self):
        table = "Orders.SemanticModel/definition/tables/Order Lines.tmdl"
        self.put(table, "\ufeff" + TABLE.replace("\n", "\r\n"))
        self.put("Other.SemanticModel/definition/tables/Order Lines.tmdl", TABLE)
        for page in ("p2", "p3"):
            self.put(f"Orders.Report/definition/pages/{page}/page.json", json.dumps({"displayName": "Main"}))
        self.save()
        self.git("tag", "marked")
        self.put(table, TABLE.replace("\tcolumn OrderID\n\t\tdataType: int64\n", ""))
        self.only("column Orders/Order Lines[OrderID]", "marked")
        self.put(table, TABLE)
        (self.root / "Orders.Report/definition/pages/p3/page.json").unlink()
        self.only("page Orders[Main]", "marked")

    def test_approval_of_a_name_with_a_hash(self):
        self.put("Orders.SemanticModel/definition/tables/T.tmdl", "table T\n\tmeasure 'Total # Orders' = 1\n")
        self.save()
        self.git("tag", "hash")
        self.put("Orders.SemanticModel/definition/tables/T.tmdl", "table T\n")
        self.put("pipeline/approved-removals.txt", "measure Orders/T[Total\n")
        self.only("Total # Orders", "hash")
        self.put("pipeline/approved-removals.txt", "measure Orders/T[Total # Orders]\n")
        self.assertEqual(self.problems("hash"), [])

    def test_moving_a_table_file_is_not_a_removal(self):
        old = self.root / "Orders.SemanticModel/definition/tables/Order Lines.tmdl"
        old.rename(old.with_name("Renamed file.tmdl"))
        self.assertEqual(self.problems(), [])

    def test_json_model_is_compared(self):
        def model(names):
            return json.dumps({"model": {"tables": [{"name": "T", "measures": [{"name": n} for n in names]}]}})
        self.put("Old.SemanticModel/model.bim", model(["A", "B"]))
        self.save()
        self.git("tag", "json")
        self.put("Old.SemanticModel/model.bim", model(["A"]))
        self.only("measure Old/T[B]", "json")

    def test_older_report_format_is_compared(self):
        pages = [{"name": "a", "displayName": "One"}, {"name": "b", "displayName": "Two"}]
        self.put("Old.Report/report.json", json.dumps({"sections": pages}))
        self.save()
        self.git("tag", "older")
        self.put("Old.Report/report.json", json.dumps({"sections": pages[:1]}))
        self.only("page Old[Two]", "older")

    def test_broken_link_local_files_and_secrets(self):
        self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {"byPath": {"path": "../Gone.SemanticModel"}}}))
        self.only("points to a model that is not here")
        self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {"byPath": {"path": "../Orders.SemanticModel"}}}))
        for path in ["Orders.SemanticModel/.pbi/cache.abf", "Orders.Report/.pbi/localSettings.json", "Old.pbix"]:
            self.put(path, "x")
            self.only("local or data file")
            (self.root / path).unlink()
        for text in ('expression S = "Server=x;Password=hunter22;"\n', '{"password":"Hunter2abc"}\n', '{"client_secret": "abcd1234"}\n', '"{\\"password\\": \\"Hunter22x\\"}"\n'):
            self.put("Orders.SemanticModel/definition/more.tmdl", text)
            self.only("looks like a password")
        self.put("Orders.SemanticModel/definition/more.tmdl", 'column Password = UPPER("x")\n')
        self.assertEqual(self.problems(), [])
        (self.root / "Orders.Report/.platform").unlink()
        self.only("no .platform file")

    def test_report_bound_by_connection_needs_a_setting(self):
        model = "11111111-2222-3333-4444-555555555555"
        for link in ({"connectionString": f"Data Source=x;semanticmodelid={model}"}, {"connectionString": None, "pbiModelDatabaseName": model}):
            self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {"byConnection": link}}))
            self.put("parameter.yml", GOOD)
            self.only("bound to published model")
            self.put("parameter.yml", GOOD + f"  - find_value: {model}\n    replace_value:\n      development: {model}\n      production: 99999999-2222-3333-4444-555555555555\n")
            self.assertEqual(self.problems(), [])
            setting = (self.root / "parameter.yml").read_text(encoding="utf-8")
            for extra in ("item_type: SemanticModel", "item_name: Other", "file_path: /Other.Report/definition.pbir", "is_regex: 'true'"):
                self.put("parameter.yml", setting + f"    {extra}\n")
                self.only("without filters or patterns")
            self.put("parameter.yml", setting.replace(f"- find_value: {model}", f"- item_type: SemanticModel\n    find_value: {model}"))
            self.only("without filters or patterns")
        self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {}}))
        self.put("parameter.yml", GOOD)
        self.only("without a model ID")

    def test_setting_for_one_report_does_not_clear_another(self):
        model = "11111111-2222-3333-4444-555555555555"
        whole = f"Data Source=x;Initial Catalog=Sales;semanticmodelid={model}"
        for name, link in (("Orders", {"connectionString": whole}), ("Other", {"connectionString": None, "pbiModelDatabaseName": model})):
            self.put(f"{name}.Report/definition.pbir", json.dumps({"datasetReference": {"byConnection": link}}))
            self.put(f"{name}.Report/.platform", "{}")
        self.put("parameter.yml", GOOD + f"  - find_value: {whole}\n    replace_value:\n      development: {whole}\n      production: {whole.replace('1111', '9999')}\n")
        self.only("Other.Report")

    def test_setting_must_change_the_model_for_production(self):
        model = "11111111-2222-3333-4444-555555555555"
        whole = f"Data Source=Dev WS;semanticmodelid={model}"
        self.put("Orders.Report/definition.pbir", json.dumps({"datasetReference": {"byConnection": {"connectionString": whole}}}))
        entry = "  - find_value: {0}\n    replace_value:\n      development: {0}\n      production: {1}\n"
        same_model = entry.format(whole, whole.replace("Dev", "Prod"))
        good = entry.format(whole, whole.replace("Dev", "Prod").replace("1111", "9999"))
        for settings in (same_model, entry.format("Dev WS", "Prod WS") + good):
            self.put("parameter.yml", GOOD + settings)
            self.only("is bound to published model")
        self.put("parameter.yml", GOOD + good)
        self.assertEqual(self.problems(), [])

    def test_settings_need_both_targets(self):
        self.put("parameter.yml", GOOD.replace("      production: prod-sql # live\n", ""))
        self.only("no value for production")
        self.put("parameter.yml", GOOD.replace("prod-sql", '""'))
        self.only("no value for production")
        self.put("parameter.yml", GOOD.replace("prod-sql", '"REPLACE_ME"'))
        self.only("REPLACE_ME")
        self.put("parameter.yml", "find_replace:\n  - find_value: a\n    replace_value:\n      _ALL_: b\n")
        self.assertEqual(self.problems(), [])
        for bad, reason in [
            (GOOD.replace(":\n      development: dev-sql\n      production: prod-sql # live", ": {development: dev-sql}"), "cannot read"),
            (GOOD.replace("replace_value:", "replace_value :"), "cannot read"),
            (GOOD.replace("replace_value:", '"replace_value":'), "cannot read"),
            (GOOD.replace("find_value: dev-sql", '"find_value": old-sql'), "cannot read"),
            (GOOD.replace("find_value: dev-sql", "find_value: |\n      old-sql"), "cannot read"),
            (GOOD.replace("find_value: dev-sql", "find_value:\n      old-sql"), "cannot read"),
            (GOOD.replace("find_value: dev-sql", 'find_value: old.*\n    is_regex: "true"'), "in no project file"),
            (GOOD.replace(": dev-sql\n      production: prod-sql # live", ": &a dev-sql\n      production: *a"), "cannot read"),
            ('"extend":\n  - x\n' + GOOD, "cannot read"),
            (GOOD.replace("prod-sql # live", "~"), "no value for production"),
            (GOOD.replace("prod-sql", "dev-sql"), "same value for both"),
            (GOOD.replace("find_value: dev-sql", "find_value: dev_sql"), "in no project file"),
            (GOOD + "semantic_model_binding:\n  models:\n    - semantic_model_name: Orders\n      connection_id:\n        development: a\n", "no value for production"),
            ("# nothing\n", "no settings"),
            ("extend:\n  - x.yml\n" + GOOD, "extend"),
        ]:
            self.put("parameter.yml", bad)
            self.assertTrue(any(reason in p for p in self.problems()), (bad, self.problems()))
        for good in [
            GOOD + "spark_pool:\n  - instance_pool_id: x\n    replace_value:\n      development:\n        type: a\n      production:\n        type: b\n",
            GOOD.replace("find_value: dev-sql", "find_value: dev.*\n    is_regex: \"true\""),
            GOOD.replace("find_value: dev-sql", "find_value: 'Server = \"dev-sql\"' # whole text"),
        ]:
            self.put("parameter.yml", good)
            self.assertEqual(self.problems(), [])
        (self.root / "parameter.yml").unlink()
        self.only("parameter.yml is missing")

    def test_secrets_and_build_variables(self):
        model = "Orders.SemanticModel/definition/more.tmdl"
        for path, text in [(model, 'expression S = "Server=x;Password=Pa$$w0rd99;"\n'), (model, 'expression S = "x;Pwd=$tart1234;"\n'),
                           (model, 'expression S = "https://x.example/f?sv=1&sig=abcdEFGH1234%2Babcdefgh"\n'), ("q.pq", 'Password="Hunter22x"\n'), ("x.yml", "password: Pa$$w0rd99\n"), ("x.yml", "password: $2a$10$abcdefgh\n"), ("s.sql", "COPY INTO t FROM 'https://a.example/b?sv=1&sig=abcdefghijklmnopqrstuvw';\n"),
                           ("q.sql", "CREATE LOGIN x WITH PASSWORD = N'Hunter22x'\n")]:
            self.put(path, text)
            self.only("looks like a password")
            (self.root / path).unlink()
        self.put("x.yml", "password: $(DbPassword)\nclient_secret: ${{ secrets.X }}\npwd: $DB_PASSWORD\nx: $[variables.pwd]\npassword: $[variables.x]\nbody = @{ client_secret = $clientSecret }\np = @{ password = $cred.GetNetworkCredential().Password }\n- curl -d \"client_secret=$clientSecret\"\n")
        self.put("login.sql", "CREATE LOGIN x WITH PASSWORD = '$(LoginPassword)';\nCREATE LOGIN y WITH PASSWORD = '${LoginPassword}';\n")
        self.put("q.sql", "SELECT 1 FROM a JOIN b ON a.password = b.password\n")
        self.put(model, "expression P = Password = Text.Upper(x)\n")
        self.assertEqual(self.problems(), [])

    def test_unexpected_json_is_reported_not_a_crash(self):
        for path, text in [("Orders.Report/definition.pbir", "[]"), ("Orders.Report/definition.pbir", '{"datasetReference": null}'),
                           ("Old.SemanticModel/model.bim", '{"model": null}'), ("Orders.Report/.platform", "[]")]:
            old = (self.root / path).read_text(encoding="utf-8") if (self.root / path).is_file() else None
            self.put(path, text)
            self.only("cannot be read")
            (self.root / path).unlink() if old is None else self.put(path, old)
        (self.root / "parameter.yml").write_bytes(GOOD.encode("utf-16"))
        self.assertTrue(any("not UTF-8" in p for p in self.problems()))

    def test_copied_item_and_merge_conflict(self):
        def item(key):
            return json.dumps({"config": {"logicalId": key}})
        key = "aaaaaaaa-0000-0000-0000-000000000001"
        self.put("Orders.Report/.platform", item(key))
        self.put("Copy.Report/.platform", item(key.upper()))
        self.only("same logicalId")
        for path in ("Orders.Report", "Copy.Report"):
            self.put(f"{path}/.platform", item("00000000-0000-0000-0000-000000000000"))
        self.assertEqual(self.problems(), [])
        self.put("Orders.SemanticModel/definition/tables/T.tmdl", "<<<<<<< HEAD\ntable T\n=======\ntable T\n>>>>>>> other\n")
        self.assertEqual(sum("merge conflict" in p for p in self.problems()), 2)

    def test_removed_or_inactive_relationship(self):
        path = "Orders.SemanticModel/definition/relationships.tmdl"
        link = "relationship 1111\n\tfromColumn: 'Order Lines'.DateKey\n\ttoColumn: Date.Key\n\n"
        self.put(path, link + link.replace("DateKey", "PaidKey"))
        self.save()
        self.git("tag", "linked")
        self.put(path, link.replace("1111", "2222") + link.replace("DateKey", "PaidKey"))
        self.assertEqual(self.problems("linked"), [])
        self.put(path, link)
        self.only("relationship Orders/'Order Lines'.PaidKey to Date.Key was removed", "linked")
        self.put(path, link + link.replace("DateKey", "PaidKey").replace("\n\n", "\n\tisActive: false\n"))
        self.only("relationship Orders/'Order Lines'.PaidKey", "linked")
        def model(links):
            return json.dumps({"model": {"relationships": links}})
        one = {"fromTable": "A", "fromColumn": "K", "toTable": "B", "toColumn": "K"}
        self.put(path, link + link.replace("DateKey", "PaidKey"))
        self.put("Old.SemanticModel/model.bim", model([one]))
        self.save()
        self.git("tag", "json-link")
        self.put("Old.SemanticModel/model.bim", model([{**one, "isActive": False}]))
        self.only("relationship Old/A.K to B.K", "json-link")

    def test_starter_settings_are_not_deployable_as_shipped(self):
        self.put("parameter.yml", (STARTER / "parameter.yml").read_text(encoding="utf-8"))
        self.assertTrue(any("REPLACE_ME" in p for p in self.problems()))

    def test_empty_repository_fails(self):
        for f in self.root.glob("Orders.*"):
            subprocess.run(["git", "-C", str(self.root), "rm", "-rq", f.name], check=True)
        self.assertIn("No PBIP report or model found", self.problems(None)[0])


class Approval(unittest.TestCase):
    def serve(self, replies):
        class Handler(http.server.BaseHTTPRequestHandler):
            def do_GET(self):
                body = next((v for k, v in replies.items() if k in self.path), None)
                self.send_response(404 if body is None else 200)
                self.end_headers()
                self.wfile.write(json.dumps(body).encode())

            def log_message(self, *_):
                pass
        server = http.server.HTTPServer(("127.0.0.1", 0), Handler)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        return f"http://127.0.0.1:{server.server_port}"

    def run_check(self, platform, replies):
        url = self.serve(replies)
        env = {"TOKEN": "t", "GITHUB_API_URL": url, "GITHUB_REPOSITORY": "o/r", "SYSTEM_COLLECTIONURI": url + "/org/", "SYSTEM_TEAMPROJECT": "My project"}
        with contextlib.redirect_stdout(io.StringIO()):
            return approval.main(platform, "production", env)

    def test_github(self):
        path = "/repos/o/r/environments/production"
        rule = {"type": "required_reviewers", "reviewers": [{"type": "User"}]}
        self.assertEqual(self.run_check("github", {path: {"protection_rules": [rule]}}), 0)
        for bad in [{}, {path: {}}, {path: {"protection_rules": [{"type": "wait_timer"}]}}, {path: {"protection_rules": [{"type": "required_reviewers", "reviewers": []}]}}]:
            self.assertEqual(self.run_check("github", bad), 1)

    def test_azure(self):
        env = {"/environments?": {"value": [{"id": 7, "name": "Production"}]}}
        good = {"type": {"name": "Approval"}, "settings": {"approvers": [{"id": "a"}]}}
        self.assertEqual(self.run_check("azure", {**env, "resourceId=7": {"value": [good]}}), 0)
        for checks in [[], [{**good, "isDisabled": True}], [{"type": {"name": "Task Check"}}], [{**good, "settings": {"approvers": []}}]]:
            self.assertEqual(self.run_check("azure", {**env, "resourceId=7": {"value": checks}}), 1)
        self.assertEqual(self.run_check("azure", {"/environments?": {"value": []}}), 1)
        self.assertEqual(self.run_check("azure", env), 1)

    def test_unreachable_or_unconfigured_stops(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(approval.main("github", "production", {}), 1)


class Starters(unittest.TestCase):
    """Rules a later edit must not lose. They do not replace a live run."""
    def test_shared_rules(self):
        gh = (STARTER / "github/deploy.yml").read_text(encoding="utf-8")
        az = (STARTER / "azure-devops/azure-pipelines.yml").read_text(encoding="utf-8")
        for text, platform in ((gh, "github"), (az, "azure")):
            self.assertIn(f"approval.py {platform} production", text)
            self.assertLess(text.index("approval.py"), text.index("pipeline/deploy.py"))
            self.assertIn("merge-base --is-ancestor", text)
            self.assertIn("fabric-cicd==1.6.0", text)
            self.assertNotRegex(text, r"(?i)secrets\.|client-secret|creds:|continue-on-error")
        self.assertIn("environment: ${{ inputs.target }}", gh)
        self.assertIn("environment: ${{ parameters.target }}", az)
        self.assertNotRegex(gh, r"\n  (push|schedule|pull_request):")
        for use in re.findall(r"uses: (\S+)", gh):
            self.assertRegex(use, r"@[0-9a-f]{40}$")
        # Typed text reaches the shell only through a variable.
        for block in re.findall(r"run: (.*?)(?=\n {6}- |\n {8}env:|\Z)", gh, re.S):
            self.assertNotIn("${{", block)

    def test_deploy_never_deletes(self):
        self.assertNotIn("unpublish", (STARTER / "deploy.py").read_text(encoding="utf-8"))

    def test_deploy_stops_early(self):
        spec = importlib.util.spec_from_file_location("deploy", STARTER / "deploy.py")
        deploy = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(deploy)
        for bad in ["", "name", "$(WORKSPACE_ID)"]:
            with self.assertRaises(SystemExit):
                deploy.main(deploy.parser.parse_args(["--target", "production", "--workspace-id", bad]))


if __name__ == "__main__":
    unittest.main()
