"""The app takes its looks from Selkeä: a slip fails here instead of waiting for a review."""

import hashlib
import re
import unittest
from pathlib import Path

SOURCES = Path(__file__).resolve().parents[2] / "Sources/AudioFormatGuard"
# The copy is never edited. A new one from Selkeä changes this line in the same commit.
TOKENS_SHA256 = "339468ff429e6f033ca586d45b521528ee98fdae26712c2af52981cb1c0c77f7"

NAMED = "red|green|blue|orange|yellow|purple|pink|cyan|mint|teal|indigo|brown|gray|black|white"
LEVELS = "primary|secondary|tertiary|quaternary|tint"
RULES = {
    "a named or raw colour": rf"Color\.({NAMED}|primary|secondary|accentColor)\b|NSColor\b|Color\((red|white|hue|nsColor):"
    rf"|(foregroundStyle|foregroundColor|fill|tint|background|strokeBorder)\(\.({NAMED}|{LEVELS})\b",
    "a font off the scale": r"\.font\(\.|\.system\(size:|design: \.(rounded|monospaced)",
    "a weight other than 400, 500 or 600": r"\.(ultraLight|thin|light|bold|heavy|black)\b|\.bold\(\)",
    "a radius off the scale": r"cornerRadius(\(|: *)[0-9]",
    "a gradient, a shadow or a material": r"Gradient|\.shadow\(|Material\b",
    "a spacing off the grid": r"\.padding\((\.\w+, *)?[0-9]|\bspacing: *[1-9]",
    "a shouted label": r'(\w\(|title: *)"[A-Z]{3,}( [A-Z]{2,})*"|\.uppercased\(\)|\.tracking\(',
    "an animation that ignores Reduce motion": r"\.ease(In|Out|InOut)\b|\.spring\(",
    "a switch: a setting is a checkbox": r"toggleStyle\(\.switch\)",
}


def code_lines(path):
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip().startswith("//"):
            yield number, line


class SelkeaTests(unittest.TestCase):
    def test_the_tokens_are_an_unedited_copy(self):
        digest = hashlib.sha256((SOURCES / "SelkeaTokens.swift").read_bytes()).hexdigest()
        self.assertEqual(digest, TOKENS_SHA256)

    def test_views_take_their_looks_from_the_tokens(self):
        for path in sorted(SOURCES.glob("*.swift")):
            if path.name == "SelkeaTokens.swift":
                continue
            for number, line in code_lines(path):
                for what, pattern in RULES.items():
                    self.assertIsNone(re.search(pattern, line), f"{path.name}:{number}: {what}: {line.strip()}")

    def test_the_rules_catch_what_the_app_used_to_do(self):
        for line in [
            ".foregroundStyle(.purple)",
            ".font(.system(size: 9, weight: .bold))",
            "RoundedRectangle(cornerRadius: 15, style: .continuous)",
            'sectionTitle("OUTPUT DEVICE", symbol: "hifispeaker")',
            ".fill(LinearGradient(colors: [",
            ".padding(15)",
        ]:
            self.assertTrue(any(re.search(p, line) for p in RULES.values()), line)

    def test_the_panel_is_a_monitoring_surface(self):
        app = (SOURCES / "AudioFormatGuardApp.swift").read_text(encoding="utf-8")
        self.assertIn(r".environment(\.selkeaDensity, .monitor)", app)
        for number, line in code_lines(SOURCES / "MenuBarView.swift"):
            self.assertNotRegex(line, r"Selkea\.Fonts\.\w+\(\)", f"MenuBarView.swift:{number}")


if __name__ == "__main__":
    unittest.main()
