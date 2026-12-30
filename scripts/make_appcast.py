#!/usr/bin/env python3
"""Write Sparkle's feed, appcast.xml, from the repository's releases.

An item is a published release that carries sparkle.json (sparkle_item.py) and the zip it
names. A pre-release is a test version: it gets Sparkle's channel mark, and only an app
that asked for test versions (UpdateChannel.swift) looks at it. Sparkle compares the build
number, so the newest build wins whatever its tag says.

    make_appcast.py --repo owner/name --out appcast.xml   (GITHUB_TOKEN optional)
"""

import argparse
import html
import json
import os
import re
import urllib.request
from datetime import datetime
from email.utils import format_datetime
from pathlib import Path
from xml.sax.saxutils import escape, quoteattr

APP = "Audio Format Guard"
RECORD = "sparkle.json"
TEST_CHANNEL = "test"
KEEP = 10
# Counted apart, so that test versions never push a release out of the feed.
KEEP_TEST = 3


def inline(text):
    text = html.escape(text, quote=False)
    text = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", text)
    text = re.sub(r"`([^`]+)`", r"<code>\1</code>", text)
    return re.sub(r"\[([^\]]+)\]\((https?://[^)\s]+)\)", r'<a href="\2">\1</a>', text)


def notes_html(body):
    """The release text (bullets and paragraphs) as HTML for Sparkle's window."""
    blocks = []
    new_paragraph = True
    for raw in (body or "").splitlines():
        line = raw.strip()
        if not line:
            new_paragraph = True
        elif line.startswith(("- ", "* ")):
            blocks.append(["li", line[2:]])
            new_paragraph = False
        elif new_paragraph:
            blocks.append(["p", line])
            new_paragraph = False
        else:
            blocks[-1][1] += " " + line
    out = "".join(f"<{tag}>{inline(text)}</{tag}>" for tag, text in blocks)
    return re.sub(r"((?:<li>.*?</li>)+)", r"<ul>\1</ul>", out)


def items(releases, fetch):
    found = []
    for release in releases:
        assets = {a["name"]: a["browser_download_url"] for a in release.get("assets", [])}
        if release.get("draft") or RECORD not in assets:
            continue
        record = fetch(assets[RECORD])
        if record.get("file") in assets:
            found.append({**record, "url": assets[record["file"]], "release": release})
    found.sort(key=lambda item: int(item["build"]), reverse=True)
    released = [i for i in found if not i["release"].get("prerelease")][:KEEP]
    tests = [i for i in found if i["release"].get("prerelease")][:KEEP_TEST]
    return sorted(released + tests, key=lambda item: int(item["build"]), reverse=True)


def shown_version(item):
    """The same words as AppVersion.display."""
    if not item["release"].get("prerelease"):
        return item["version"]
    return " ".join(filter(None, [item["version"], "test", item.get("testBuild")]))


def appcast(releases, fetch):
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        '<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">',
        "<channel>",
        f"<title>{APP}</title>",
    ]
    for item in items(releases, fetch):
        release = item["release"]
        version = escape(shown_version(item))
        date = datetime.fromisoformat(release["published_at"].replace("Z", "+00:00"))
        lines += ["<item>", f"<title>{APP} {version}</title>"]
        if release.get("prerelease"):
            lines.append(f"<sparkle:channel>{TEST_CHANNEL}</sparkle:channel>")
        lines += [
            f"<pubDate>{format_datetime(date)}</pubDate>",
            f"<sparkle:version>{escape(item['build'])}</sparkle:version>",
            f"<sparkle:shortVersionString>{version}</sparkle:shortVersionString>",
            "<sparkle:minimumSystemVersion>"
            f"{escape(item['minimumSystemVersion'])}</sparkle:minimumSystemVersion>",
            f"<link>{escape(release.get('html_url', ''))}</link>",
            f"<description>{escape(notes_html(release.get('body')))}</description>",
            f"<enclosure url={quoteattr(item['url'])} length=\"{int(item['length'])}\" "
            'type="application/octet-stream" '
            f"sparkle:edSignature={quoteattr(item['edSignature'])}/>",
            "</item>",
        ]
    return "\n".join([*lines, "</channel>", "</rss>", ""])


def get(url):
    if not url.startswith("https://"):
        raise SystemExit(f"not an https address: {url}")
    request = urllib.request.Request(url, headers={"User-Agent": "appcast"})
    token = os.environ.get("GITHUB_TOKEN")
    if token and url.startswith("https://api.github.com/"):
        request.add_header("Authorization", f"Bearer {token}")
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.loads(response.read())


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n", maxsplit=1)[0])
    parser.add_argument("--repo", required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    releases = get(f"https://api.github.com/repos/{args.repo}/releases?per_page=100")
    text = appcast(releases, get)
    args.out.write_text(text, encoding="utf-8")
    print(f"{args.out}: {text.count('<item>')} items")


if __name__ == "__main__":
    main()
