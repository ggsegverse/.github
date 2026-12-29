#!/bin/sh
# Generates codemeta.json from a fixture pyproject.toml and checks the fields.
set -eu
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cat > "$dir/pyproject.toml" <<'TOML'
[project]
name = "demo"
version = "1.2.3"
description = "A demo"
license = "MIT"
requires-python = ">=3.10"
authors = [{ name = "First Last" }]
keywords = ["brain"]
dependencies = ["pandas>=2.0"]

[project.urls]
Homepage = "https://example.org/demo/"
Repository = "https://github.com/example/demo"
Issues = "https://github.com/example/demo/issues"

[tool.codemeta]
developmentStatus = "https://www.repostatus.org/#active"
authors = [{ name = "First M. Last", orcid = "0000-0000-0000-0000", affiliation = "Somewhere" }]
TOML
"${PYTHON:-python3}" "$(dirname "$0")/codemeta-from-pyproject.py" "$dir/pyproject.toml" > "$dir/codemeta.json"
"${PYTHON:-python3}" - "$dir/codemeta.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
assert m["identifier"] == "demo" and m["version"] == "1.2.3", m
assert m["license"] == "https://spdx.org/licenses/MIT"
assert m["codeRepository"] == "https://github.com/example/demo"
assert m["issueTracker"].endswith("/issues") and m["url"] == "https://example.org/demo/"
assert m["runtimePlatform"] == "Python >=3.10"
a = m["author"][0]
assert (a["givenName"], a["familyName"]) == ("First M.", "Last"), a
assert a["@id"] == "https://orcid.org/0000-0000-0000-0000"
assert a["affiliation"]["name"] == "Somewhere"
assert m["developmentStatus"].endswith("#active")
assert m["softwareRequirements"] == ["pandas>=2.0"] and m["keywords"] == ["brain"]
PY
echo "codemeta-from-pyproject: ok"
