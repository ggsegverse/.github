#!/usr/bin/env python3
"""Write codemeta.json for a Python project from its pyproject.toml, to stdout.

Reads [project] and, when present, [tool.codemeta] for what pyproject has no
field for: author ORCIDs and affiliations, and the development status.
"""

import json
import sys
import tomllib
from pathlib import Path

CONTEXT = "https://doi.org/10.5063/schema/codemeta-2.0"
PYTHON = {"@type": "ComputerLanguage", "name": "Python", "url": "https://www.python.org"}


def person(author: dict) -> dict:
    if "familyName" in author:
        given, family = author.get("givenName", ""), author["familyName"]
    else:
        given, _, family = author["name"].rpartition(" ")
    entry = {"@type": "Person", "givenName": given, "familyName": family}
    if author.get("orcid"):
        entry["@id"] = f"https://orcid.org/{author['orcid']}"
    if author.get("affiliation"):
        entry["affiliation"] = {"@type": "Organization", "name": author["affiliation"]}
    return entry


def codemeta(pyproject: Path) -> dict:
    data = tomllib.loads(pyproject.read_text())
    project = data["project"]
    urls = project.get("urls", {})
    extra = data.get("tool", {}).get("codemeta", {})
    license_id = project.get("license")
    if isinstance(license_id, dict):
        license_id = license_id.get("text")
    meta = {
        "@context": CONTEXT,
        "@type": "SoftwareSourceCode",
        "identifier": project["name"],
        "name": project["name"],
        "description": project.get("description"),
        "version": project.get("version"),
        "license": f"https://spdx.org/licenses/{license_id}" if license_id else None,
        "codeRepository": urls.get("Repository"),
        "issueTracker": urls.get("Issues"),
        "url": urls.get("Homepage") or urls.get("Documentation"),
        "programmingLanguage": PYTHON,
        "runtimePlatform": f"Python {project['requires-python']}" if "requires-python" in project else None,
        "author": [person(a) for a in extra.get("authors") or project.get("authors", [])],
        "keywords": project.get("keywords"),
        "softwareRequirements": project.get("dependencies"),
        "developmentStatus": extra.get("developmentStatus"),
    }
    return {k: v for k, v in meta.items() if v not in (None, [], {})}


if __name__ == "__main__":
    path = Path(sys.argv[1] if len(sys.argv) > 1 else "pyproject.toml")
    print(json.dumps(codemeta(path), indent=2))
