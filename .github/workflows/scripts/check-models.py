import os
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


WORKFLOW_PATH = Path(".github/workflows/zoneauraz-tests.yml")
MANIFEST_PATH = Path("ZoneAuraZ/manifest.xml")
OPTIONS_LINE = "        options:"
OPTION_PATTERN = re.compile(r"^          - ([A-Za-z0-9_]+)\s*$")
MANIFEST_NAMESPACE = "{http://www.garmin.com/xml/connectiq}"


def write_warning(message: str) -> None:
    print(f"::warning::{message}")
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as summary:
        summary.write("> [!WARNING]\n")
        summary.write(f"> {message}\n")


def main() -> int:
    try:
        workflow_text = WORKFLOW_PATH.read_text(encoding="utf-8")
        workflow_lines = workflow_text.splitlines()
        try:
            options_index = workflow_lines.index(OPTIONS_LINE)
        except ValueError:
            raise ValueError("could not find the model dropdown options in the workflow")
        workflow_models = []
        for line in workflow_lines[options_index + 1:]:
            option_match = OPTION_PATTERN.fullmatch(line)
            if option_match is None:
                break
            workflow_models.append(option_match.group(1))

        manifest = ET.parse(MANIFEST_PATH).getroot()
        manifest_models = [
            product.attrib["id"]
            for product in manifest.iter(f"{MANIFEST_NAMESPACE}product")
        ]
    except (OSError, ET.ParseError, KeyError, ValueError) as error:
        write_warning(f"Could not compare workflow model choices with the manifest: {error}")
        return 0

    missing_from_manifest = sorted(set(workflow_models) - set(manifest_models))
    missing_from_workflow = sorted(set(manifest_models) - set(workflow_models))
    if not missing_from_manifest and not missing_from_workflow:
        print("Workflow model choices match ZoneAuraZ/manifest.xml.")
        return 0

    details = []
    if missing_from_manifest:
        details.append(
            "Workflow choices absent from manifest: " + ", ".join(missing_from_manifest)
        )
    if missing_from_workflow:
        details.append(
            "Manifest models absent from workflow choices: " + ", ".join(missing_from_workflow)
        )
    write_warning("Model choices have drifted from ZoneAuraZ/manifest.xml. " + "; ".join(details))
    return 0


if __name__ == "__main__":
    sys.exit(main())
