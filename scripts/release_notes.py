#!/usr/bin/env python3
"""Print the release text for a tag, from CHANGELOG.md.

A release (v26.12.02.2) gets its own section. A test version (v26.12.02.2-test.1) gets
what is under [Unreleased]: what is new since the release it builds on. The tag must name
the version in build-app.sh, and a release must have moved its notes out of [Unreleased].
The headings (Added, Changed, Fixed) are left out: the update window shows one plain list.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TAG = re.compile(r"v([0-9]+(?:\.[0-9]+)+)(-test(?:\.[0-9]+)?)?")


def section(changelog, name):
    heading = re.search(r"(?m)^## \[" + re.escape(name) + r"\].*$", changelog)
    if heading is None:
        return ""
    body = re.split(r"(?m)^## ", changelog[heading.end() :], maxsplit=1)[0]
    lines = [line for line in body.splitlines() if line.strip() and not line.startswith("### ")]
    return "\n".join(lines)


def notes(tag, changelog, version):
    parts = TAG.fullmatch(tag)
    if parts is None:
        raise SystemExit(f"{tag} is not a release tag (v{version}) or a test tag (v{version}-test.1)")
    if parts[1] != version:
        raise SystemExit(f"{tag} does not match the version in build-app.sh, {version}")
    name = "Unreleased" if parts[2] else f"v{version}"
    text = section(changelog, name)
    if not text:
        raise SystemExit(f"CHANGELOG.md has nothing under [{name}]")
    return text


def app_version():
    script = (ROOT / "build-app.sh").read_text(encoding="utf-8")
    return re.search(r'(?m)^version="([^"]+)"$', script)[1]


if __name__ == "__main__":
    print(notes(sys.argv[1], (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"), app_version()))
