#!/usr/bin/env python3
#
# test_missing_links.py - test local link and JSON file selection
#
# Copyright (c) 2026 by Landon Curt Noll.  All Rights Reserved.
#
# Permission to use, copy, modify, and distribute this software and
# its documentation for any purpose and without fee is hereby granted,
# provided that the above copyright, this permission notice and text
# this comment, and the disclaimer below appear in all of the following:
#
#       supporting documentation
#       source copies
#       source works derived from this source
#       binaries derived from this source or from derived source
#
# LANDON CURT NOLL DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE,
# INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO
# EVENT SHALL LANDON CURT NOLL BE LIABLE FOR ANY SPECIAL, INDIRECT OR
# CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF
# USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
# OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
# PERFORMANCE OF THIS SOFTWARE.
#
# chongo (Landon Curt Noll, http://www.isthe.com/chongo/index.html) /\oo/\
#
# Share and enjoy! :-)
#
"""Regression tests for Markdown link and JSON file selection.

Tests use disposable Git repositories and exercise the public wrappers.
"""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path


VERSION = "1.0.4 2026-12-04"
CHECKER = Path(__file__).resolve().with_name("find-missing-links.sh")
JSON_CHECKER = CHECKER.with_name("find-invalid-json.sh")


class MissingLinksTest(unittest.TestCase):
    """Exercise the public shell entry point in a disposable Git repository."""

    def setUp(self):
        """Create tracked-source fixtures in a temporary Git repository."""
        # A separate index ensures fixtures have the same tracked-file semantics.
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        self.write("bin/md2html.cfg", "index.md\npublished.md\n*.md\n\t-E\n\t200\n*\n\t-E\n\t201\n")
        self.write("index.html", '<h1 id="about">About</h1><a name="space here"></a>')
        self.write("published.html", '<h1 id="target">Target</h1>')
        self.write("sub/index.html", '<h1 id="directory">Directory</h1>')
        self.write("file.c", "int main(void) { return 0; }\n")
        self.write("published.md", "# Target\n")
        self.write("docs/other.md", "# Other\n")

    def write(self, name, content):
        """Write one fixture, creating its parent directories as needed."""
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def check(self, files):
        """Write and stage Markdown fixtures, then return checker status and errors."""
        for name, content in files.items():
            self.write(name, content)
        subprocess.run(["git", "add", "--", "*.md"], cwd=self.root, check=True)
        result = subprocess.run(
            [str(CHECKER), "-d", str(self.root)],
            cwd=self.root, capture_output=True, text=True,
        )
        return result.returncode, result.stderr

    def test_backend_version_does_not_require_repository(self):
        """Report the Python backend version without reading site configuration."""
        backend = CHECKER.with_name("check_local_links.py")
        result = subprocess.run(
            ["python3", str(backend), "--version"], cwd=self.root,
            capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertRegex(result.stdout, r"^\d+\.\d+\.\d+ \d{4}-\d{2}-\d{2}\n$")

    def test_valid_links_and_ignored_code(self):
        """Cover supported link forms and Markdown code exclusions together."""
        result, errors = self.check({
            "index.md": """# About

[same](#about) [query](?foo=1#about)
[encoded](#space%20here) [file](file.c#ignored)
[directory](sub/#directory) [directory without slash](sub#directory)
[cross](published.md#target) [external](https://example.test/missing)
[external token](%%REPO_URL%%/not-local)
[unpublished](docs/other.md#ignored) [reference][ref]

[ref]: published.md?query#target

`[ignored](missing-inline)`

    [ignored](missing-indented)

~~~
[ignored](missing-fenced)
~~~

```
[ignored](missing-backtick-fence)
```
""",
            "docs/readme.md": """# Repeat
# Repeat

[same](#repeat) [duplicate](?q#repeat-1)
[published](../published.md#target)
[unpublished](other.md#ignored)
""",
        })
        self.assertEqual(result, 0, errors)

    def test_invalid_links(self):
        """Each missing target or HTML fragment must produce a failure."""
        cases = {
            "missing file": "[bad](missing.c)",
            "missing anchor": "[bad](published.html#missing)",
            "missing anchor with query": "[bad](published.html?q#missing)",
            "missing Markdown": "[bad](missing.md#missing)",
            "missing non-html": "[bad](missing.tar.bz2)",
        }
        for name, link in cases.items():
            with self.subTest(name=name):
                result, errors = self.check({"index.md": link + "\n"})
                self.assertEqual(result, 1)
                self.assertIn("missing", errors)

    def test_unbuilt_published_target(self):
        """An existing source does not substitute for its missing HTML output."""
        (self.root / "published.html").unlink()
        result, errors = self.check({"index.md": "[bad](published.md#target)\n"})
        self.assertEqual(result, 1)
        self.assertIn("missing file: published.html", errors)

    def test_missing_unpublished_heading(self):
        """Same-page links in unpublished documents use Pandoc heading IDs."""
        result, errors = self.check({"docs/readme.md": "# Heading\n\n[bad](?q#missing)\n"})
        self.assertEqual(result, 1)
        self.assertIn("missing heading", errors)

    def test_untracked_markdown_is_not_scanned(self):
        """Untracked Markdown cannot introduce link failures."""
        result, errors = self.check({"index.md": "# About\n"})
        self.assertEqual(result, 0, errors)
        self.write("untracked.md", "[bad](missing.c)\n")
        result = subprocess.run(
            [str(CHECKER), "-d", str(self.root)],
            cwd=self.root, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_all_files_includes_ignored_and_hidden_markdown(self):
        """Only -a scans untracked and ignored Markdown, not Git metadata."""
        self.write(".gitignore", "ignored/\n")
        self.write("index.md", "# About\n")
        subprocess.run(["git", "add", "--", "index.md", ".gitignore"],
                       cwd=self.root, check=True)
        self.write("ignored/bad.md", "[bad](missing-ignored.c)\n")
        self.write(".hidden/bad.md", "[bad](missing-hidden.c)\n")
        self.write("untracked.md", "[bad](missing-untracked.c)\n")
        self.write("ignored/not-markdown.md.bak", "[bad](missing-backup.c)\n")
        self.write(".git/metadata.md", "[bad](missing-git.c)\n")
        result = subprocess.run(
            [str(CHECKER), "-d", str(self.root)], capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        result = subprocess.run(
            [str(CHECKER), "-a", "-d", str(self.root)], capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 1, result.stderr)
        for name in ("missing-ignored.c", "missing-hidden.c", "missing-untracked.c"):
            self.assertIn(name, result.stderr)
        self.assertNotIn("missing-backup.c", result.stderr)
        self.assertNotIn("missing-git.c", result.stderr)

    def test_relative_topdir(self):
        """A relative -d path must still identify the selected repository."""
        self.write("index.md", "# About\n")
        subprocess.run(["git", "add", "--", "*.md"], cwd=self.root, check=True)
        result = subprocess.run(
            [str(CHECKER), "-d", self.root.name],
            cwd=self.root.parent, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)


class InvalidJsonTest(unittest.TestCase):
    """Exercise JSON selection and validation in a disposable Git repository."""

    def setUp(self):
        """Create a repository without touching the actual site."""
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)

    def write(self, name, content):
        """Create a JSON or other fixture under the temporary root."""
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def run_checker(self, *args, env=None):
        """Return the public script's result for the temporary repository."""
        return subprocess.run(
            [str(JSON_CHECKER), *args, "-d", str(self.root)],
            cwd=self.root, capture_output=True, text=True, env=env,
        )

    def test_default_and_all_file_selection(self):
        """Tracked working files are the default; -a also checks ignored files."""
        self.write(".gitignore", "ignored/\n")
        self.write("tracked space.json", "{}\n")
        self.write("deleted.json", "{}\n")
        subprocess.run(["git", "add", "--", ".gitignore", "tracked space.json", "deleted.json"],
                       cwd=self.root, check=True)
        (self.root / "deleted.json").unlink()
        self.write("ignored/bad.json", "{\n")
        self.write(".hidden/bad.json", "{\n")
        self.write("untracked.json", "{\n")
        self.write("not-json.json.bak", "{\n")
        self.write(".git/metadata.json", "{\n")
        result = self.run_checker()
        self.assertEqual(result.returncode, 0, result.stderr)
        result = self.run_checker("-a")
        self.assertEqual(result.returncode, 1, result.stderr)
        for name in ("ignored/bad.json", ".hidden/bad.json", "untracked.json"):
            self.assertIn(name, result.stderr)
        self.assertNotIn("metadata.json", result.stderr)
        self.assertNotIn("not-json.json.bak", result.stderr)
        self.assertIn("3 invalid JSON file(s)", result.stderr)

        self.write("tracked space.json", "{\n")
        result = self.run_checker()
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("tracked space.json", result.stderr)
        self.assertNotIn("untracked.json", result.stderr)

    def test_unusual_tracked_filename_and_parser_failure(self):
        """Preserve filenames containing newlines and report parser failures."""
        self.write("line\nbreak.json", "{}\n")
        subprocess.run(["git", "add", "--", "line\nbreak.json"],
                       cwd=self.root, check=True)
        self.assertEqual(self.run_checker().returncode, 0)
        self.write("line\nbreak.json", "{\n")
        result = self.run_checker()
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("line\nbreak.json", result.stderr)
        self.assertIn("1 invalid JSON file(s)", result.stderr)

        fake = self.root / "tools/jparse"
        self.write("tools/jparse", "#!/bin/sh\n"
                   'if [ "$1" = -V ]; then echo "jparse version: 2.1.1"; exit 0; fi\n'
                   "exit 7\n")
        fake.chmod(0o755)
        env = os.environ.copy()
        env["PATH"] = str(fake.parent) + os.pathsep + env["PATH"]
        result = self.run_checker(env=env)
        self.assertEqual(result.returncode, 10, result.stderr)
        self.assertIn("jparse failed", result.stderr)

    def test_empty_tracked_set_and_enumeration_error(self):
        """No tracked JSON is successful, but an invalid Git root is not."""
        self.assertEqual(self.run_checker().returncode, 0)
        # A separate non-repository root must not inherit the fixture's Git index.
        with tempfile.TemporaryDirectory() as directory:
            result = subprocess.run(
                [str(JSON_CHECKER), "-d", directory], cwd=self.root,
                capture_output=True, text=True,
            )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("cannot enumerate tracked JSON files", result.stderr)


if __name__ == "__main__":
    unittest.main()
