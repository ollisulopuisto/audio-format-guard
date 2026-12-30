"""The update feed, the release text and the record that joins them to a build."""

import base64
import re
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import make_appcast  # noqa: E402
import release_notes  # noqa: E402
import sparkle_item  # noqa: E402
import sparkle_public_key  # noqa: E402

SPARKLE = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
SIGNATURE = "x" * 86 + "=="
ZIP = "AudioFormatGuard.zip"


def release(tag, build, *, test=False, draft=False, record=True, body="- Better."):
    names = [ZIP] + (["sparkle.json"] if record else [])
    return {
        "tag_name": tag,
        "draft": draft,
        "prerelease": test,
        "published_at": "2026-12-30T10:00:00Z",
        "body": body,
        "html_url": f"https://gh/{tag}",
        "assets": [{"name": n, "browser_download_url": f"https://dl/{build}/{n}"} for n in names],
    }


def feed(*releases):
    def fetch(url):
        return {
            "file": ZIP,
            "version": "26.12.02.2",
            "build": url.split("/")[3],
            "testBuild": "bc6fd10",
            "edSignature": SIGNATURE,
            "length": 99,
            "minimumSystemVersion": "13.0",
        }

    return ET.fromstring(make_appcast.appcast(list(releases), fetch)).findall("./channel/item")


class FeedTests(unittest.TestCase):
    def test_a_test_version_is_marked_and_named(self):
        test, released = feed(
            release("v1", "202612300900"), release("v1-test.1", "202612301000", test=True)
        )
        self.assertEqual(test.find(SPARKLE + "channel").text, "test")
        self.assertEqual(test.find(SPARKLE + "shortVersionString").text, "26.12.02.2 test bc6fd10")
        self.assertIsNone(released.find(SPARKLE + "channel"))
        self.assertEqual(released.find(SPARKLE + "shortVersionString").text, "26.12.02.2")

    def test_test_versions_never_push_a_release_out(self):
        tests = [release(f"t{n}", f"2026123011{n:02}", test=True) for n in range(20)]
        marked = [i.find(SPARKLE + "channel") is not None for i in feed(release("v1", "202612300900"), *tests)]
        self.assertEqual(marked, [True] * make_appcast.KEEP_TEST + [False])

    def test_drafts_and_releases_without_a_record_are_left_out(self):
        found = feed(
            release("v1", "202612300900", draft=True), release("v2", "202612300901", record=False)
        )
        self.assertEqual(found, [])

    def test_the_item_carries_what_sparkle_checks(self):
        (item,) = feed(release("v1", "202612300900"))
        self.assertEqual(item.find(SPARKLE + "version").text, "202612300900")
        self.assertEqual(item.find(SPARKLE + "minimumSystemVersion").text, "13.0")
        enclosure = item.find("enclosure")
        self.assertEqual(enclosure.get("url"), f"https://dl/202612300900/{ZIP}")
        self.assertEqual(enclosure.get("length"), "99")
        self.assertEqual(enclosure.get(SPARKLE + "edSignature"), SIGNATURE)

    def test_notes_become_html_whole(self):
        self.assertEqual(
            make_appcast.notes_html("- **One** & `two`,\n  wrapped.\n- Three.\n\nPlain."),
            "<ul><li><b>One</b> &amp; <code>two</code>, wrapped.</li><li>Three.</li></ul><p>Plain.</p>",
        )

    def test_the_app_and_the_feed_name_the_same_channel(self):
        source = (ROOT / "Sources/AudioFormatGuard/UpdateChannel.swift").read_text(encoding="utf-8")
        self.assertIn(f'static let test = "{make_appcast.TEST_CHANNEL}"', source)


class RecordTests(unittest.TestCase):
    INFO = {
        "CFBundleShortVersionString": "26.12.02.2",
        "CFBundleVersion": "202612301000",
        "AFGTestBuild": "",
        "LSMinimumSystemVersion": "13.0",
    }

    def record(self, line, **changes):
        with tempfile.TemporaryDirectory() as folder:
            archive = Path(folder, ZIP)
            archive.write_bytes(b"d" * 10)
            return sparkle_item.record(archive, {**self.INFO, **changes}, line)

    def test_the_record_is_the_builds_own(self):
        item = self.record(f'sparkle:edSignature="{SIGNATURE}" length="10"')
        self.assertEqual((item["build"], item["length"]), ("202612301000", 10))

    def test_another_files_signature_or_an_old_build_number_is_refused(self):
        with self.assertRaises(SystemExit):
            self.record(f'sparkle:edSignature="{SIGNATURE}" length="11"')
        with self.assertRaises(SystemExit):
            self.record("error")
        with self.assertRaises(SystemExit):
            self.record(f'sparkle:edSignature="{SIGNATURE}" length="10"', CFBundleVersion="8")


class ReleaseTextTests(unittest.TestCase):
    CHANGELOG = "# C\n\n## [Unreleased]\n\n### Added\n- New.\n\n## [v1.2] - 2026\n\n### Fixed\n- Old.\n"

    def test_a_release_and_a_test_version_get_their_own_text(self):
        self.assertEqual(release_notes.notes("v1.2", self.CHANGELOG, "1.2"), "- Old.")
        self.assertEqual(release_notes.notes("v1.2-test.1", self.CHANGELOG, "1.2"), "- New.")

    def test_a_tag_that_does_not_fit_stops_the_release(self):
        for tag, version in [("v1.3", "1.2"), ("v1.2-beta", "1.2"), ("v1.3", "1.3")]:
            with self.assertRaises(SystemExit):
                release_notes.notes(tag, self.CHANGELOG, version)

    def test_the_version_in_the_build_script_is_the_newest_release(self):
        newest = re.search(r"(?m)^## \[v([^\]]+)\]", (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"))
        self.assertEqual(release_notes.app_version(), newest[1])


class KeyTests(unittest.TestCase):
    def test_the_public_key_of_rfc_8032_test_1(self):
        seed = bytes.fromhex("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60")
        self.assertEqual(
            sparkle_public_key.public_key(base64.b64encode(seed).decode()),
            "11qYAYKxCrfVS/7TyWQHOg7hcvPapiMlrwIaaPcHURo=",
        )


if __name__ == "__main__":
    unittest.main()
