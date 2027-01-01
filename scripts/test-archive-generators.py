#!/usr/bin/env python3
"""Regression tests for the archive HTML and RSS generators (no delivery)."""

import importlib.util
from pathlib import Path
import tempfile
import unittest
import xml.etree.ElementTree as ET
from unittest.mock import patch

SCRIPTS = Path(__file__).resolve().parent


def load_generator(filename):
    spec = importlib.util.spec_from_file_location(filename, SCRIPTS / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


index = load_generator("generate-index.py")
rss = load_generator("generate-rss.py")


class ArchiveGeneratorTests(unittest.TestCase):
    def test_current_python_and_legacy_frontend_are_both_rendered(self):
        date = "2026-12-31"
        with tempfile.TemporaryDirectory() as directory:
            archive = Path(directory)
            for name, title in {
                f"{date}-python-craft.md": "Python example",
                f"{date}-frontend.md": "Legacy frontend example",
                "2026-12-30-frontend.md": "Older frontend example",
                "2026-12-29-python_craft.md": "Normalized Python filename",
                f"{date}-qa-report.md": "Internal QA",
            }.items():
                (archive / name).write_text(f"# {title}\n", encoding="utf-8")
            days = index.parse_archive_dir(archive)

        self.assertEqual(set(days[date]), {"python-craft", "frontend"})
        self.assertEqual(set(days["2026-12-30"]), {"frontend"})
        self.assertEqual(set(days["2026-12-29"]), {"python-craft"})
        page = index.generate_day_html(date, days[date], None, None)
        self.assertIn('id="section-python-craft"', page)
        self.assertIn('href="#section-python-craft"', page)
        self.assertIn("🐍 Python Craft", page)
        self.assertIn("Python example", page)
        self.assertIn('id="section-frontend"', page)
        self.assertIn("Legacy frontend example", page)
        self.assertNotIn("Internal QA", page)
        archive_html = index.generate_archive_html(days)
        self.assertIn('🐍 Python Craft</span>', archive_html)
        self.assertIn('🎨 Frontend</span>', archive_html)
        self.assertIn("4 total sections", archive_html)

    def test_rss_output_is_valid_xml_and_preserves_legal_unicode(self):
        # A literal control character in old content must not corrupt the feed.
        source = "# 课文 🐍\nA\x14B & <tag> ]]>\n\n```python\nprint('中文')\n```\n"
        with tempfile.TemporaryDirectory() as directory:
            archive = Path(directory) / "archive"
            archive.mkdir()
            docs = Path(directory) / "docs"
            path = archive / "2026-12-31-python-craft.md"
            path.write_text(source, encoding="utf-8")
            output = docs / "feed.xml"
            with patch.multiple(rss, ARCHIVE_DIR=str(archive), DOCS_DIR=str(docs),
                                OUTPUT_XML=str(output)):
                rss.main()
            tree = ET.parse(output)
            description = tree.findtext("./channel/item/description")
            self.assertIn("课文 🐍", description)
            self.assertIn("A\ufffdB &amp; &lt;tag&gt;", description)
            self.assertIn("]]&gt;", description)
            self.assertNotIn("\x14", output.read_text(encoding="utf-8"))
            self.assertEqual(path.read_text(encoding="utf-8"), source)

        self.assertEqual(rss.xml_safe_text("\t\n\r中文🐍"), "\t\n\r中文🐍")
        self.assertEqual(rss.xml_safe_text("\x00\x0b\ud800\ufffe\uffff"), "\ufffd" * 5)

    def test_checked_in_feed_is_well_formed(self):
        tree = ET.parse(SCRIPTS.parent / "docs" / "feed.xml")
        self.assertEqual(tree.getroot().tag, "rss")
        self.assertTrue(tree.findall("./channel/item"))


if __name__ == "__main__":
    unittest.main()
