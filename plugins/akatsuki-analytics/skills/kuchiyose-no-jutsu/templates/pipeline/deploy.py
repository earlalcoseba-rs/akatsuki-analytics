"""Publish the PBIP items in this repository to one workspace with Microsoft's fabric-cicd package.

It adds and updates items. It never deletes items from the workspace.
Runs on the build machine after sign-in and approval. See docs/delivery.md for what it leaves behind.
"""
import argparse
import re

from check import TARGETS, check

parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("--workspace-id", required=True)
parser.add_argument("--target", required=True, choices=TARGETS)
parser.add_argument("--root", default=".")


def main(options):
    if not re.fullmatch(r"[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}", options.workspace_id):
        raise SystemExit("STOP The workspace ID is missing or is not a GUID.")
    problems = check(options.root)
    if problems:
        raise SystemExit("STOP " + "\n".join(problems))
    from azure.identity import AzureCliCredential
    from fabric_cicd import FabricWorkspace, append_feature_flag, publish_all_items

    # Otherwise a failed connection binding is only a log line.
    append_feature_flag("enable_strict_semantic_model_binding")
    workspace = FabricWorkspace(
        workspace_id=options.workspace_id,
        environment=options.target,
        repository_directory=options.root,
        item_type_in_scope=["SemanticModel", "Report"],
        token_credential=AzureCliCredential(),
    )
    publish_all_items(workspace)
    print(f"Published to {options.target}. Not done yet: finish the release checklist in docs/delivery.md.")


if __name__ == "__main__":
    main(parser.parse_args())
