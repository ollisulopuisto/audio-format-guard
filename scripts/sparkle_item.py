#!/usr/bin/env python3
"""Write sparkle.json: what the update feed needs to know about one release.

The release workflow signs the zip with Sparkle's sign_update and passes its line here.
The rest is read from the built app, so the feed cannot say something else than the app.
make_appcast.py reads the record once the release is published.
"""

import argparse
import json
import plistlib
import re
from pathlib import Path

LINE = re.compile(r'sparkle:edSignature="([A-Za-z0-9+/=]{80,100})"\s+length="(\d+)"')


def record(archive, info, signature_line):
    found = LINE.search(signature_line)
    if found is None:
        raise SystemExit("sign_update gave no signature")
    length = archive.stat().st_size
    if int(found[2]) != length:
        raise SystemExit(f"the signature is for {found[2]} bytes, {archive.name} has {length}")
    if not re.fullmatch(r"20\d{10}", info["CFBundleVersion"]):
        raise SystemExit(f"bad build number {info['CFBundleVersion']!r} (want YYYYMMDDHHMM)")
    return {
        "file": archive.name,
        "version": info["CFBundleShortVersionString"],
        "build": info["CFBundleVersion"],
        "testBuild": info.get("AFGTestBuild", ""),
        "edSignature": found[1],
        "length": length,
        "minimumSystemVersion": info["LSMinimumSystemVersion"],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n", maxsplit=1)[0])
    parser.add_argument("--archive", type=Path, required=True)
    parser.add_argument("--info-plist", type=Path, required=True)
    parser.add_argument("--signature", required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    item = record(args.archive, plistlib.loads(args.info_plist.read_bytes()), args.signature)
    args.out.write_text(json.dumps(item, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
