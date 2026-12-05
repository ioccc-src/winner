#!/usr/bin/env python3
#
# test_quick_deps.py - test quick HTML build dependencies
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
"""Regression tests for quick-build prerequisites and provenance.

The helper tests use synthetic timestamps and a controllable clock. Generator
tests run real scripts on a disposable miniature site, comparing quick output
with full builds without modifying the working repository.
"""

import json
import os
from pathlib import Path
import signal
import shutil
import subprocess
import tempfile
import time
import unittest


VERSION = "1.6.1 2026-12-04"
HELPER = Path(__file__).with_name("quick-deps.sh").resolve()
PHASES = (
    "top", "head", "body", "topbar", "header", "navbar",
    "before-content", "after-content", "footer", "bottom",
)


class SignatureHelpTest(unittest.TestCase):
    """Check that signature help works without a repository or site files."""

    def test_help_describes_modes_and_does_not_build(self):
        script = HELPER.with_name("html-signatures.sh")
        with tempfile.TemporaryDirectory() as directory:
            result = subprocess.run(
                ["bash", str(script), "-h"], cwd=directory, capture_output=True, text=True,
            )
            self.assertEqual(result.returncode, 2)
            self.assertIn("usage:", result.stderr)
            self.assertIn("all|missing", result.stderr)
            self.assertIn("do not generate or modify", result.stderr)
            self.assertEqual(list(Path(directory).iterdir()), [])


class QuickDependenciesTest(unittest.TestCase):
    """Use a miniature site so timestamp checks never alter repository files."""

    def setUp(self):
        """Create an old but internally consistent page and provenance record.

        A fake date command allows year changes without altering the system
        clock; timestamps are fixed so each test can isolate one dependency.
        """
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "bin").mkdir()
        (self.root / "inc").mkdir()
        shutil.copyfile(HELPER, self.root / "bin/quick-deps.sh")
        shutil.copyfile(HELPER.with_name("html_cache.py"), self.root / "bin/html_cache.py")
        for name in (
            "bin/md2html.sh", "bin/md2html.cfg", "bin/pandoc-wrapper.sh",
            "bin/subst.default.sh", ".top", "source.md", "page.html",
            *(f"inc/{phase}.default.html" for phase in PHASES),
            "inc/navbar.empty.html",
        ):
            (self.root / name).write_text("fixture\n")
        (self.root / "bin/md2html.cfg").write_text(
            "source.md\n\t-H\n\tnavbar=empty\n\t-o\n\tbin/subst.default.sh\n"
            "*.md\n\t-E\n\t200\n*\n\t-E\n\t201\n"
        )
        for path in self.root.rglob("*"):
            if path.is_file():
                os.utime(path, (100, 100))
        self.env = os.environ.copy()
        clock = self.root / "clock"
        clock.mkdir()
        (clock / "date").write_text(
            '#!/bin/sh\nif [ "$1" = "+%Y" ]; then echo "$FAKE_YEAR"; '
            'else exec /bin/date "$@"; fi\n'
        )
        (clock / "date").chmod(0o755)
        self.env["PATH"] = str(clock) + os.pathsep + self.env["PATH"]
        self.env["FAKE_YEAR"] = "2026"
        self.record()

    def run_helper(self, action, match="source.md", source="source.md", options=()):
        """Invoke a sourced helper in the fixture, passing options as an array.

        Recording is preceded by invalidation, as in the actual generators.
        Return the subprocess result so callers can inspect failures.
        """
        return subprocess.run(
            ["bash", "-c", '. bin/quick-deps.sh; trap quick_html_abort EXIT; action="$1"; match="$2"; '
             'source="$3"; shift 3; TOOL_OPTION=("$@"); '
             'if [[ $action == record ]]; then quick_html_invalidate page.html || exit 1; fi; '
             '"quick_html_$action" page.html "$match" "$source"',
             "test", action, match, source, *options],
            cwd=self.root, env=self.env, check=False, capture_output=True,
        )

    def current(self, match="source.md", source="source.md", options=()):
        """Return whether the fixture output is accepted as current."""
        return self.run_helper("current", match, source, options).returncode == 0

    def record(self, match="source.md", options=()):
        """Create a valid fixture record, failing the test on helper errors."""
        result = self.run_helper("record", match, options=options)
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        os.utime(self.root / ".quick-html-cache/page.html.sig", (100, 100))

    def test_helper_version_preserves_caller_version(self):
        """Expose a separate helper version without changing the caller's version."""
        result = subprocess.run(
            ["bash", "-c", 'VERSION=caller; . bin/quick-deps.sh; '
             'printf "%s\\n%s\\n" "$VERSION" "$QUICK_DEPS_VERSION"'],
            cwd=self.root, env=self.env, check=True, capture_output=True, text=True,
        )
        caller, version = result.stdout.splitlines()
        self.assertEqual(caller, "caller")
        self.assertRegex(version, r"^\d+\.\d+\.\d+ \d{4}-\d{2}-\d{2}$")

    def test_equal_and_older_inputs_are_current(self):
        """Accept dependencies with timestamps equal to or older than output."""
        self.assertTrue(self.current())
        os.utime(self.root / "source.md", (99, 99))
        self.assertTrue(self.current())

    def test_missing_or_newer_input_requires_rebuild(self):
        """Reject a source that is newer than the output or no longer exists."""
        os.utime(self.root / "source.md", (101, 101))
        self.assertFalse(self.current())
        (self.root / "source.md").unlink()
        self.assertFalse(self.current())

    def test_missing_output_requires_rebuild(self):
        """Reject a record when its HTML output has been removed."""
        (self.root / "page.html").unlink()
        self.assertFalse(self.current())

    def test_missing_or_corrupt_record_requires_rebuild(self):
        """Require a readable, matching record rather than trusting timestamps."""
        record = self.root / ".quick-html-cache/page.html.sig"
        record.unlink()
        self.assertFalse(self.current())
        record.write_text("invalid\n")
        self.assertFalse(self.current())

    def test_in_progress_build_prevents_cache_hits(self):
        """A previous record must not be used while a forced build is running."""
        result = subprocess.run(
            ["bash", "-c", '. bin/quick-deps.sh; TOOL_OPTION=(); '
             'quick_html_invalidate page.html source.md source.md', "test"],
            cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertTrue((self.root / ".quick-html-cache/page.html.sig.pending").exists())
        self.assertFalse(self.current())

    def test_options_changed_and_restored_require_rebuild(self):
        """Distinguish records generated with different converter options."""
        self.assertFalse(self.current(options=("-t", "custom", "-w", "https://example.org")))
        self.record(options=("-t", "custom", "-w", "https://example.org"))
        self.assertTrue(self.current(options=("-t", "custom", "-w", "https://example.org")))
        self.assertFalse(self.current())

    def test_cache_check_revalidates_after_fingerprinting(self):
        """Reject a marker, missing record, or newer input appearing mid-check."""
        ready = self.root / "fingerprint-ready"
        release = self.root / "fingerprint-release"
        shasum = self.root / "clock/shasum"
        real_shasum = shutil.which("shasum")
        shasum.write_text(
            '#!/usr/bin/env bash\n'
            'if [[ ${BLOCK_FINGERPRINT-} == yes ]]; then\n'
            '    : > fingerprint-ready\n'
            '    while [[ ! -e fingerprint-release ]]; do sleep 0.05; done\n'
            'fi\n'
            'exec "$REAL_SHASUM" "$@"\n'
        )
        shasum.chmod(0o755)
        self.env["REAL_SHASUM"] = real_shasum
        marker = self.root / ".quick-html-cache/page.html.sig.pending"
        record = self.root / ".quick-html-cache/page.html.sig"
        for change in ("forced-build", "missing-record", "newer-input"):
            with self.subTest(change=change):
                os.utime(self.root / "source.md", (100, 100))
                self.record()
                ready.unlink(missing_ok=True)
                release.unlink(missing_ok=True)
                env = self.env.copy()
                env["BLOCK_FINGERPRINT"] = "yes"
                reader = subprocess.Popen(
                    ["bash", "-c", '. bin/quick-deps.sh; TOOL_OPTION=(); '
                     'quick_html_current page.html source.md source.md', "test"],
                    cwd=self.root, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                )
                try:
                    deadline = time.monotonic() + 15
                    while not ready.exists() and reader.poll() is None and time.monotonic() < deadline:
                        time.sleep(0.05)
                    self.assertTrue(ready.exists(), "cache check did not reach fingerprinting")
                    if change == "forced-build":
                        locked = subprocess.run(
                            ["bash", "-c", '. bin/quick-deps.sh; TOOL_OPTION=(); '
                             'quick_html_invalidate page.html source.md source.md', "test"],
                            cwd=self.root, env=self.env, capture_output=True, text=True,
                        )
                        self.assertEqual(locked.returncode, 0, locked.stderr)
                        self.assertTrue(marker.exists())
                        self.assertTrue(record.exists())
                    elif change == "missing-record":
                        record.unlink()
                    else:
                        os.utime(self.root / "source.md", (101, 101))
                finally:
                    release.touch()
                    _, stderr = reader.communicate(timeout=20)
                self.assertNotEqual(reader.returncode, 0, stderr.decode())
                marker.unlink(missing_ok=True)

    def test_author_membership_change_during_fingerprinting_is_not_a_hit(self):
        """A newly added old-dated author must invalidate a running cache check."""
        author = self.root / "author"
        author.mkdir()
        (author / "one.json").write_text("{}\n")
        command = (
            '. bin/quick-deps.sh; QUICK_HTML_GENERATOR=bin/gen-location.sh; '
            'TOOL_OPTION=(); '
        )
        recorded = subprocess.run(
            ["bash", "-c", command + 'quick_html_invalidate page.html && '
             'quick_html_record page.html source.md'], cwd=self.root, env=self.env,
            capture_output=True, text=True,
        )
        self.assertEqual(recorded.returncode, 0, recorded.stderr)
        ready = self.root / "fingerprint-ready"
        release = self.root / "fingerprint-release"
        shasum = self.root / "clock/shasum"
        shasum.write_text(
            '#!/usr/bin/env bash\n'
            'if [[ -e fingerprint-first ]]; then\n'
            '    : > fingerprint-ready\n'
            '    while [[ ! -e fingerprint-release ]]; do sleep 0.05; done\n'
            'else\n'
            '    : > fingerprint-first\n'
            'fi\n'
            'exec "$REAL_SHASUM" "$@"\n'
        )
        shasum.chmod(0o755)
        env = self.env.copy()
        env["REAL_SHASUM"] = shutil.which("shasum")
        reader = subprocess.Popen(
            ["bash", "-c", command + 'quick_html_current page.html source.md source.md'],
            cwd=self.root, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        try:
            deadline = time.monotonic() + 15
            while not ready.exists() and reader.poll() is None and time.monotonic() < deadline:
                time.sleep(0.05)
            self.assertTrue(ready.exists(), "fingerprint did not start")
            added = author / "two.json"
            added.write_text("{}\n")
            os.utime(added, (1, 1))
        finally:
            release.touch()
            _, stderr = reader.communicate(timeout=20)
        self.assertNotEqual(reader.returncode, 0, stderr)

    def test_author_membership_change_during_build_rejects_record(self):
        """Do not certify output generated from a changing author list."""
        author = self.root / "author"
        author.mkdir()
        (author / "one.json").write_text("{}\n")
        result = subprocess.run(
            ["bash", "-c", '. bin/quick-deps.sh; trap quick_html_abort EXIT; '
             'QUICK_HTML_GENERATOR=bin/gen-location.sh; TOOL_OPTION=(); '
             'quick_html_invalidate page.html || exit 1; '
             'echo "{}" > author/two.json; '
             'quick_html_record page.html source.md'],
            cwd=self.root, env=self.env, capture_output=True, text=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("author files changed during generation", result.stderr)
        self.assertFalse((self.root / ".quick-html-cache/page.html.sig").exists())

    def test_output_replacement_requires_rebuild_even_with_old_timestamp(self):
        """Detect changed HTML bytes even when its timestamp is unchanged."""
        (self.root / "page.html").write_text("different output\n")
        os.utime(self.root / "page.html", (100, 100))
        self.assertFalse(self.current())

    def test_year_rollover_and_date_range_transitions(self):
        """Invalidate on year changes and on changes to the date-range file."""
        self.env["FAKE_YEAR"] = "2027"
        self.assertFalse(self.current())
        date_range = self.root / ".date-range"
        date_range.write_text("1984-2024\n")
        os.utime(date_range, (99, 99))
        self.record()
        self.env["FAKE_YEAR"] = "2028"
        self.assertFalse(self.current())
        self.record()
        date_range.write_text("1984-2025\n")
        os.utime(date_range, (99, 99))
        self.assertFalse(self.current())
        date_range.unlink()
        self.assertFalse(self.current())

    def test_inherited_date_range_and_empty_file_override(self):
        """Track inherited date ranges, except when an empty file overrides one."""
        self.env["DATE_RANGE"] = "1984-2000"
        self.assertFalse(self.current())
        self.record()
        self.assertTrue(self.current())
        date_range = self.root / ".date-range"
        date_range.write_text("")
        os.utime(date_range, (99, 99))
        self.assertFalse(self.current())
        self.record()
        self.env["DATE_RANGE"] = "1984-2001"
        self.assertTrue(self.current())

    def test_failed_record_does_not_create_valid_record(self):
        """Leave no valid record if the generated output cannot be fingerprinted."""
        self.run_helper("invalidate")
        (self.root / "page.html").unlink()
        self.assertNotEqual(self.run_helper("record").returncode, 0)
        self.assertFalse((self.root / ".quick-html-cache/page.html.sig").exists())

    def test_year_change_during_build_does_not_create_record(self):
        """Reject a record if the year changed between invalidation and recording."""
        result = subprocess.run(
            ["bash", "-c", '. bin/quick-deps.sh; TOOL_OPTION=(); '
             'quick_html_invalidate page.html; export FAKE_YEAR=2027; '
             'quick_html_record page.html source.md'],
            cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / ".quick-html-cache/page.html.sig").exists())

    def test_empty_output_requires_rebuild(self):
        """Reject an empty HTML file even if an old record still exists."""
        (self.root / "page.html").write_text("")
        self.assertFalse(self.current())

    def test_newer_template_and_date_range_require_rebuild(self):
        """Rebuild when a selected template or date-range file is newer."""
        os.utime(self.root / "inc/head.default.html", (101, 101))
        self.assertFalse(self.current())
        os.utime(self.root / "inc/head.default.html", (100, 100))
        (self.root / ".date-range").write_text("fixture\n")
        os.utime(self.root / ".date-range", (101, 101))
        self.assertFalse(self.current())

    def test_unselected_template_does_not_invalidate(self):
        """Track the configured navbar template, not the unused default."""
        os.utime(self.root / "inc/navbar.default.html", (101, 101))
        self.assertTrue(self.current())
        os.utime(self.root / "inc/navbar.empty.html", (101, 101))
        self.assertFalse(self.current())

    def test_year_navigation_uses_the_selected_phase(self):
        """Track the year navbar phase selected by position in the year list."""
        (self.root / ".top").write_text("1984\n1985\n")
        (self.root / "bin/md2html.cfg").write_text("[12][0-9][0-9][0-9]/README.md\n")
        for phase in ("first", "mid", "last"):
            (self.root / f"inc/navbar.year.{phase}.html").write_text("fixture\n")
            os.utime(self.root / f"inc/navbar.year.{phase}.html", (100, 100))
        os.utime(self.root / ".top", (100, 100))
        os.utime(self.root / "bin/md2html.cfg", (100, 100))
        os.utime(self.root / "inc/navbar.year.last.html", (101, 101))
        self.record("1984/README.md")
        self.assertTrue(self.current("1984/README.md"))
        os.utime(self.root / "inc/navbar.year.first.html", (101, 101))
        self.assertFalse(self.current("1984/README.md"))

    def test_entry_navigation_tracks_the_entry_list(self):
        """Invalidate an entry when its navigation ordering changes."""
        (self.root / ".allyear").write_text("1984/one\n1984/two\n")
        (self.root / "bin/md2html.cfg").write_text("[12][0-9][0-9][0-9]/*/README.md\n")
        for phase in ("first", "mid", "last"):
            (self.root / f"inc/navbar.{phase}.html").write_text("fixture\n")
            os.utime(self.root / f"inc/navbar.{phase}.html", (100, 100))
        os.utime(self.root / ".allyear", (100, 100))
        os.utime(self.root / "bin/md2html.cfg", (100, 100))
        self.record("1984/one/README.md")
        self.assertTrue(self.current("1984/one/README.md"))
        os.utime(self.root / ".allyear", (101, 101))
        self.assertFalse(self.current("1984/one/README.md"))


class QuickGeneratorTest(unittest.TestCase):
    """Compare real quick and full generation in a disposable miniature site."""

    def setUp(self):
        """Copy generator inputs into a temporary site with a controllable year."""
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        repo = HELPER.parent.parent
        shutil.copytree(repo / "bin", self.root / "bin")
        shutil.copytree(repo / "inc", self.root / "inc")
        (self.root / "author").mkdir()
        shutil.copyfile(repo / ".top", self.root / ".top")
        shutil.copyfile(repo / "about.md", self.root / "about.md")
        shutil.copyfile(repo / "index.md", self.root / "index.md")
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        self.env = os.environ.copy()
        clock = self.root / "clock"
        clock.mkdir()
        (clock / "date").write_text(
            '#!/bin/sh\nif [ "$1" = "+%Y" ]; then echo "$FAKE_YEAR"; '
            'else exec /bin/date "$@"; fi\n'
        )
        (clock / "date").chmod(0o755)
        self.env["PATH"] = str(clock) + os.pathsep + self.env["PATH"]
        self.env["FAKE_YEAR"] = "2026"

    def generate(self, *args, page="about", success=True):
        """Run the top-page generator and assert its expected exit status."""
        result = subprocess.run(
            ["bin/gen-top-html.sh", *args, page],
            cwd=self.root, env=self.env, capture_output=True,
        )
        if success:
            self.assertEqual(result.returncode, 0, result.stderr.decode())
        else:
            self.assertNotEqual(result.returncode, 0)
        return result

    def test_quick_matches_full_across_options_and_year_rollover(self):
        """Compare full and quick pages after option changes and year rollover."""
        output = self.root / "about.html"
        self.generate("-Q")
        original = output.read_bytes()
        timestamp = output.stat().st_mtime_ns
        self.generate("-Q")
        self.assertEqual(output.stat().st_mtime_ns, timestamp)

        options = ("-t", "custom tagline", "-w", "https://example.org")
        self.generate("-Q", *options)
        custom = output.read_bytes()
        self.assertNotEqual(custom, original)
        self.generate(*options)
        self.assertEqual(output.read_bytes(), custom)

        self.generate()
        self.assertEqual(output.read_bytes(), original)
        self.generate("-Q", *options)
        self.assertEqual(output.read_bytes(), custom)
        self.generate("-Q")
        self.assertEqual(output.read_bytes(), original)
        self.env["FAKE_YEAR"] = "2027"
        self.generate("-Q")
        rollover = output.read_bytes()
        self.assertNotEqual(rollover, original)
        self.generate()
        self.assertEqual(output.read_bytes(), rollover)

    def test_fixed_copyright_still_tracks_year_substitutions(self):
        """Rebuild year substitutions even when the copyright range is fixed."""
        (self.root / ".date-range").write_text("1984-2000\n")
        output = self.root / "index.html"
        self.generate("-Q", page="index")
        original = output.read_bytes()
        self.env["FAKE_YEAR"] = "2027"
        self.generate("-Q", page="index")
        rollover = output.read_bytes()
        self.assertNotEqual(rollover, original)
        self.generate(page="index")
        self.assertEqual(output.read_bytes(), rollover)

    def test_selected_page_options_leave_other_page_untouched(self):
        """Keep a separate page current when only another page's options change."""
        self.generate("-Q", page="about")
        self.generate("-Q", page="index")
        index = self.root / "index.html"
        timestamp = index.stat().st_mtime_ns
        self.generate("-Q", "-t", "changed tagline", page="about")
        self.generate("-Q", page="index")
        self.assertEqual(index.stat().st_mtime_ns, timestamp)

    def test_full_top_generation_populates_quick_record(self):
        """Reuse full-build provenance only with matching top-page options."""
        output = self.root / "about.html"
        self.generate("-t", "custom tagline")
        self.assertTrue((self.root / ".quick-html-cache/about.html.sig").is_file())
        timestamp = output.stat().st_mtime_ns
        self.generate("-Q", "-t", "custom tagline")
        self.assertEqual(output.stat().st_mtime_ns, timestamp)
        self.generate("-Q")
        self.assertNotEqual(output.stat().st_mtime_ns, timestamp)

    def test_identical_full_build_preserves_html_and_record_timestamps(self):
        """A forced rebuild must not advance timestamps for unchanged output."""
        self.generate("-v", "1")
        output = self.root / "about.html"
        record = self.root / ".quick-html-cache/about.html.sig"
        before = (output.stat().st_mtime_ns, record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        self.generate("-v", "1")
        self.assertEqual((output.stat().st_mtime_ns, record.stat().st_mtime_ns, record.stat().st_ctime_ns), before)

    def prepare_year(self):
        """Copy a real year's metadata and entry inputs into the disposable site.

        Return the year directory for tests that add their own fixture pages.
        """
        repo = HELPER.parent.parent
        year = self.root / "1984"
        year.mkdir()
        for name in (".year", "README.md"):
            shutil.copyfile(repo / "1984" / name, year / name)
        shutil.copyfile(repo / ".allyear", self.root / ".allyear")
        for entry in (year / ".year").read_text().splitlines():
            target = self.root / entry
            target.mkdir()
            for name in (".entry.json", ".path", "README.md"):
                shutil.copyfile(repo / entry / name, target / name)
        return year

    def test_year_outputs_rebuild_independently_and_match_full(self):
        """Rebuild changed year pages independently and match full generation."""
        year = self.prepare_year()
        for name in ("rules", "guidelines", "challenge"):
            (year / f"{name}.md").write_text(f"# {name.title()}\n\nFixture.\n")

        def generate_year(*args):
            """Run the year generator with test options and require success."""
            result = subprocess.run(
                ["bin/gen-year-index.sh", *args, "1984"],
                cwd=self.root, env=self.env, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())

        outputs = [year / f"{name}.html" for name in ("index", "rules", "guidelines", "challenge")]
        generate_year("-Q")
        before = [path.stat().st_mtime_ns for path in outputs]
        generate_year("-Q")
        self.assertEqual([path.stat().st_mtime_ns for path in outputs], before)
        (year / "rules.md").write_text("# Rules\n\nUpdated fixture.\n")
        generate_year("-Q")
        self.assertIn(b"Updated fixture.", outputs[1].read_bytes())
        self.assertEqual(
            [outputs[i].stat().st_mtime_ns for i in (0, 2, 3)],
            [before[i] for i in (0, 2, 3)],
        )
        generate_year("-Q", "-t", "custom tagline")
        quick = [path.read_bytes() for path in outputs]
        for path in outputs:
            path.unlink()
        generate_year("-t", "custom tagline")
        self.assertEqual([path.read_bytes() for path in outputs], quick)
        (self.root / ".quick-html-cache/1984/rules.html.sig").unlink()
        generate_year("-t", "custom tagline")
        before = [path.stat().st_mtime_ns for path in outputs]
        generate_year("-Q", "-t", "custom tagline")
        self.assertEqual([path.stat().st_mtime_ns for path in outputs], before)

    def test_full_entry_generation_populates_quick_record(self):
        """Let the quick entry generator reuse matching full-build provenance."""
        self.prepare_year()
        repo = HELPER.parent.parent
        shutil.copyfile(repo / "author/Anonymous_1984.json", self.root / "author/Anonymous_1984.json")
        entry = "1984/anonymous"
        for name in ("anonymous.c", "anonymous.orig.c"):
            shutil.copyfile(repo / entry / name, self.root / entry / name)
        output = self.root / entry / "index.html"

        def generate_entry(script, *args):
            """Run either entry generator for the fixture and require success."""
            result = subprocess.run(
                [f"bin/{script}", *args, entry], cwd=self.root, env=self.env,
                capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())

        generate_entry("readme2index.sh", "-v", "1")
        record = self.root / ".quick-html-cache" / entry / "index.html.sig"
        self.assertTrue(record.is_file())
        before = output.stat().st_mtime_ns
        signature_before = (record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        generate_entry("readme2index.sh", "-v", "1")
        self.assertEqual((record.stat().st_mtime_ns, record.stat().st_ctime_ns), signature_before)
        self.assertEqual(output.stat().st_mtime_ns, before)
        generate_entry("quick-readme2index.sh", "-v", "1")
        self.assertEqual(output.stat().st_mtime_ns, before)
        # A newer quick generator invalidates the old record even when a full
        # rebuild produces byte-identical HTML.
        quick_script = self.root / "bin/quick-readme2index.sh"
        newer = record.stat().st_mtime_ns + 1
        os.utime(quick_script, ns=(newer, newer))
        generate_entry("readme2index.sh", "-v", "1")
        self.assertEqual(output.stat().st_mtime_ns, before)
        self.assertGreaterEqual(record.stat().st_mtime_ns, quick_script.stat().st_mtime_ns)
        refreshed = (record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        generate_entry("quick-readme2index.sh", "-v", "1")
        self.assertEqual((record.stat().st_mtime_ns, record.stat().st_ctime_ns), refreshed)
        generate_entry("readme2index.sh", "-v", "1", "-d", str(self.root))
        before = output.stat().st_mtime_ns
        generate_entry("quick-readme2index.sh", "-v", "1", "-d", str(self.root))
        self.assertEqual(output.stat().st_mtime_ns, before)
        generate_entry("quick-readme2index.sh", "-v", "1", "-t", "different tagline")
        self.assertNotEqual(output.stat().st_mtime_ns, before)

    def test_full_year_build_recovers_from_trusted_stale_signature(self):
        """A forced build must not trust a signature made for stale HTML."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n1985\n")
        (self.root / "1985").mkdir()
        (self.root / "1985/.year").write_text("")
        command = ["bin/gen-year-index.sh", "-v", "1", "1984"]
        result = subprocess.run(command, cwd=self.root, env=self.env, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        output = self.root / "1984/index.html"
        original = output.read_bytes()
        output.write_text("stale HTML\n")
        result = subprocess.run(
            ["bash", "bin/html-signatures.sh", "all"], cwd=self.root,
            env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        result = subprocess.run(
            ["bin/gen-year-index.sh", "-v", "1", "-Q", "1984"],
            cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual(output.read_text(), "stale HTML\n")
        result = subprocess.run(command, cwd=self.root, env=self.env, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual(output.read_bytes(), original)

    def test_make_authors_and_location_populate_quick_records(self):
        """Reuse full author and location builds, and invalidate failed builds."""
        self.prepare_year()
        repo = HELPER.parent.parent
        author = json.loads((repo / "author/Anonymous_1984.json").read_text())
        for handle in ("Anonymous_1984", "Fixture"):
            author["author_handle"] = handle
            data = json.dumps(author, indent=4).replace('": ', '" : ')
            (self.root / f"author/{handle}.json").write_text(data + "\n")
        shutil.copyfile(repo / "Makefile", self.root / "Makefile")
        (self.root / "template").mkdir()
        shutil.copyfile(repo / "template/var.mk", self.root / "template/var.mk")
        for target, output_name in (
            ("gen_authors", "authors.html"), ("quick_authors", "authors.html"),
            ("gen_location", "location.html"), ("quick_location", "location.html"),
        ):
            result = subprocess.run(
                ["/usr/bin/make", target], cwd=self.root, env=self.env, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())
            output = self.root / output_name
            if target.startswith("gen_"):
                before = output.stat().st_mtime_ns
                self.assertTrue((self.root / f".quick-html-cache/{output_name}.sig").is_file())
            else:
                self.assertEqual(output.stat().st_mtime_ns, before)
        records = [self.root / f".quick-html-cache/{name}.html.sig"
                   for name in ("authors", "location")]
        before_records = [record.stat().st_mtime_ns for record in records]
        temporary = self.root / "author/.temporary"
        temporary.touch()
        temporary.unlink()
        for target in ("quick_authors", "quick_location"):
            result = subprocess.run(
                ["/usr/bin/make", target], cwd=self.root, env=self.env, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual([record.stat().st_mtime_ns for record in records], before_records)
        (self.root / "author/Fixture.json").unlink()
        result = subprocess.run(
            ["/usr/bin/make", "quick_location"], cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertNotEqual(records[1].stat().st_mtime_ns, before_records[1])
        failing_location = self.root / "clock/location"
        failing_location.write_text("#!/bin/sh\nexit 1\n")
        failing_location.chmod(0o755)
        failed = subprocess.run(
            ["/usr/bin/make", "gen_authors"], cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertNotEqual(failed.returncode, 0)
        self.assertFalse((self.root / ".quick-html-cache/authors.html.sig").exists())

    def test_full_years_and_other_generation_populate_quick_records(self):
        """Reuse full years and other-page builds; do not cache failed years."""
        year = self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        (year / "1984.tar.bz2").write_bytes(b"fixture")
        (year / "anonymous/details.md").write_text("# Details\n\nFixture.\n")
        for script, output in (
            ("gen-years.sh", self.root / "years.html"),
            ("gen-other-html.sh", year / "anonymous/details.html"),
        ):
            for args in ([], ["-Q"]):
                result = subprocess.run(
                    [f"bin/{script}", *args], cwd=self.root, env=self.env, capture_output=True,
                )
                self.assertEqual(result.returncode, 0, result.stderr.decode())
                if not args:
                    before = output.stat().st_mtime_ns
                    record = self.root / ".quick-html-cache" / (str(output.relative_to(self.root)) + ".sig")
                    self.assertTrue(record.is_file())
                else:
                    self.assertEqual(output.stat().st_mtime_ns, before)
        original = (self.root / "years.html").read_bytes()
        (year / "anonymous/.entry.json").unlink()
        failed = subprocess.run(
            ["bin/gen-years.sh"], cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertNotEqual(failed.returncode, 0)
        self.assertFalse((self.root / ".quick-html-cache/years.html.sig").exists())
        self.assertEqual((self.root / "years.html").read_bytes(), original)

    def test_other_generator_propagates_subshell_cleanup_failures(self):
        """Early subshell exits and EXIT cleanup failures reach the parent."""
        year = self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        (year / "anonymous/details.md").write_text("# Details\n")
        helper = self.root / "bin/quick-deps.sh"
        original_helper = helper.read_text()
        converter = self.root / "bin/othermd2html.sh"
        original_converter = converter.read_text()
        for failure in ("record", "converter", "exit-cleanup"):
            with self.subTest(failure=failure):
                overrides = (
                    '\nfunction quick_html_abort { [[ -z ${QUICK_HTML_PENDING-} ]]; }\n'
                )
                if failure == "record":
                    overrides += 'function quick_html_record { return 1; }\n'
                elif failure == "exit-cleanup":
                    overrides += 'function quick_html_record { return 0; }\n'
                helper.write_text(original_helper + overrides)
                converter.write_text(
                    "#!/usr/bin/env bash\nexit 1\n" if failure == "converter"
                    else original_converter
                )
                result = subprocess.run(
                    ["bin/gen-other-html.sh"], cwd=self.root, env=self.env,
                    capture_output=True, text=True,
                )
                self.assertNotEqual(result.returncode, 0, result.stderr)
                self.assertIn("markdown processing failed", result.stderr)
                marker = self.root / ".quick-html-cache/1984/anonymous/details.html.sig.pending"
                marker.unlink(missing_ok=True)

    def test_failed_years_build_never_becomes_a_cache_hit(self):
        """Retry a failing years build rather than accepting its failed output."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        for _ in range(2):
            result = subprocess.run(
                ["bin/gen-years.sh", "-Q"], cwd=self.root, env=self.env,
                capture_output=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b"compressed tarball", result.stderr)
            self.assertFalse((self.root / ".quick-html-cache/years.html.sig").exists())

    def test_dry_run_and_failed_generation_do_not_record(self):
        """Preserve records during dry runs and remove them after failed builds."""
        self.generate("-Q")
        record = self.root / ".quick-html-cache/about.html.sig"
        original = record.read_bytes()
        self.generate("-Q", "-n", "-t", "changed tagline")
        self.assertEqual(record.read_bytes(), original)
        self.generate("-Q", "-N", "-t", "changed tagline")
        self.assertEqual(record.read_bytes(), original)
        self.generate("-n", "-t", "changed tagline")
        self.assertEqual(record.read_bytes(), original)
        pandoc = self.root / "clock/pandoc"
        pandoc.write_text("#!/bin/sh\nexit 1\n")
        pandoc.chmod(0o755)
        self.generate("-t", "changed tagline", success=False)
        self.assertFalse(record.exists())

    def test_signature_targets_populate_only_generated_pages(self):
        """Create trusted records without rebuilding or touching HTML."""
        year = self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        self.generate("-v", "1")
        output = self.root / "about.html"
        original_time = output.stat().st_mtime_ns
        record = self.root / ".quick-html-cache/about.html.sig"
        record.unlink()
        orphan = self.root / ".quick-html-cache/missing.html.sig"
        orphan.write_text("obsolete\n")
        standalone = year / "anonymous/standalone.html"
        standalone.write_text("not generated\n")
        for mode in ("missing", "all"):
            result = subprocess.run(
                ["bash", "bin/html-signatures.sh", mode], cwd=self.root,
                env=self.env, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())
            self.assertTrue(record.is_file())
            self.assertFalse(orphan.exists())
            self.assertFalse(
                (self.root / ".quick-html-cache/1984/anonymous/standalone.html.sig").exists()
            )
            self.assertEqual(output.stat().st_mtime_ns, original_time)
            # A matching record must let quick mode skip the converter.
            pandoc = self.root / "clock/pandoc"
            pandoc.write_text("#!/bin/sh\nexit 1\n")
            pandoc.chmod(0o755)
            self.generate("-v", "1", "-Q")
            pandoc.unlink()
            if mode == "missing":
                before = (record.stat().st_mtime_ns, record.stat().st_ctime_ns)
                result = subprocess.run(
                    ["bash", "bin/html-signatures.sh", "missing"], cwd=self.root,
                    env=self.env, capture_output=True,
                )
                self.assertEqual(result.returncode, 0, result.stderr.decode())
                self.assertEqual((record.stat().st_mtime_ns, record.stat().st_ctime_ns), before)
        record.write_text("stale signature\n")
        before = record.stat().st_mtime_ns
        result = subprocess.run(
            ["bash", "bin/html-signatures.sh", "missing"], cwd=self.root,
            env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual(record.read_text(), "stale signature\n")
        self.assertEqual(record.stat().st_mtime_ns, before)
        result = subprocess.run(
            ["bash", "bin/html-signatures.sh", "all"], cwd=self.root,
            env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertNotEqual(record.read_text(), "stale signature\n")
        self.assertEqual(output.stat().st_mtime_ns, original_time)

    def test_unchanged_output_keeps_timestamp_after_dependency_change(self):
        """Use the record timestamp when a rebuild leaves HTML unchanged."""
        self.generate("-Q")
        output = self.root / "about.html"
        before = output.stat().st_mtime_ns
        source = self.root / "about.md"
        # A timestamp-only source change forces one rebuild, not an HTML write.
        record = self.root / ".quick-html-cache/about.html.sig"
        os.utime(record, ns=(before - 2_000_000_000, before - 2_000_000_000))
        os.utime(source, ns=(before - 1_000_000_000, before - 1_000_000_000))
        self.generate("-Q")
        self.assertEqual(output.stat().st_mtime_ns, before)
        pandoc = self.root / "clock/pandoc"
        pandoc.write_text("#!/bin/sh\nexit 1\n")
        pandoc.chmod(0o755)
        self.generate("-Q")

    def test_signature_make_targets(self):
        """Exercise both public Make targets using an existing generated page."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        repo = HELPER.parent.parent
        shutil.copyfile(repo / "Makefile", self.root / "Makefile")
        (self.root / "template").mkdir()
        shutil.copyfile(repo / "template/var.mk", self.root / "template/var.mk")
        self.generate("-v", "1")
        record = self.root / ".quick-html-cache/about.html.sig"
        record.unlink()
        for target in ("quick_sig", "sig"):
            result = subprocess.run(
                ["make", target], cwd=self.root, env=self.env, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr.decode())
            self.assertTrue(record.is_file())

    def test_check_and_cleanup_lock_targets(self):
        """Report markers without changing them, then invalidate their records."""
        repo = HELPER.parent.parent
        shutil.copyfile(repo / "Makefile", self.root / "Makefile")
        (self.root / "template").mkdir()
        shutil.copyfile(repo / "template/var.mk", self.root / "template/var.mk")

        def run(target):
            return subprocess.run(
                ["make", target], cwd=self.root, env=self.env, capture_output=True, text=True,
            )

        self.assertEqual(run("check_locks").returncode, 0)
        cache = self.root / ".quick-html-cache"
        nested = cache / "nested directory"
        nested.mkdir(parents=True)
        record = nested / "page.html.sig"
        record.write_text("existing signature\n")
        marker = nested / "page.html.sig.pending"
        marker.touch()
        missing_record_marker = cache / "missing.html.sig.pending"
        missing_record_marker.touch()
        html = self.root / "about.html"
        html.write_text("unchanged HTML\n")
        before = html.stat().st_mtime_ns

        result = run("check_locks")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(".quick-html-cache/nested directory/page.html.sig.pending", result.stdout)
        self.assertIn(".quick-html-cache/missing.html.sig.pending", result.stdout)
        self.assertIn("make cleanup_locks", result.stdout)
        self.assertIn("active builds", result.stdout)
        self.assertTrue(marker.exists())
        self.assertEqual(record.read_text(), "existing signature\n")
        result = run("test")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("make cleanup_locks", result.stdout)
        result = run("www")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("make cleanup_locks", result.stdout)
        self.assertNotIn("begin make clobber", result.stdout)

        result = run("cleanup_locks")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("all builds and signature commands have stopped", result.stdout)
        self.assertFalse(marker.exists())
        self.assertFalse(missing_record_marker.exists())
        self.assertFalse(record.exists())
        self.assertEqual(html.read_text(), "unchanged HTML\n")
        self.assertEqual(html.stat().st_mtime_ns, before)
        self.assertEqual(run("check_locks").returncode, 0)

        record.mkdir()
        marker.touch()
        result = run("cleanup_locks")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("ERROR", result.stderr)
        self.assertTrue(marker.exists())

    def test_lock_check_does_not_follow_cache_symlinks(self):
        """Reject symlinked cache directories instead of missing their markers."""
        repo = HELPER.parent.parent
        shutil.copyfile(repo / "Makefile", self.root / "Makefile")
        (self.root / "template").mkdir()
        shutil.copyfile(repo / "template/var.mk", self.root / "template/var.mk")
        outside = self.root / "outside"
        outside.mkdir()
        marker = outside / "page.html.sig.pending"
        marker.touch()
        cache = self.root / ".quick-html-cache"
        cache.symlink_to(outside, target_is_directory=True)
        result = subprocess.run(
            ["make", "check_locks"], cwd=self.root, env=self.env, capture_output=True, text=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("not a directory", result.stderr)
        cache.unlink()
        cache.mkdir()
        (cache / "linked").symlink_to(outside, target_is_directory=True)
        for target in ("check_locks", "cleanup_locks"):
            result = subprocess.run(
                ["make", target], cwd=self.root, env=self.env, capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("symlinked cache directory", result.stderr)
        self.assertTrue(marker.exists())

    def test_signature_writers_cannot_sign_during_failed_generation(self):
        """A missing or stale record stays unavailable throughout generation."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        converter = self.root / "bin/md2html.sh"
        original_converter = converter.read_bytes()
        source = self.root / "about.md"
        original_source = source.read_bytes()
        output = self.root / "about.html"
        record = self.root / ".quick-html-cache/about.html.sig"
        marker = self.root / ".quick-html-cache/about.html.sig.pending"
        ready = self.root / "converter-ready"
        release = self.root / "converter-release"

        for mode in ("all", "missing"):
            for record_state in ("stale", "missing"):
                with self.subTest(mode=mode, record_state=record_state):
                    converter.write_bytes(original_converter)
                    source.write_bytes(original_source)
                    self.generate("-v", "1")
                    old_html = output.read_bytes()
                    source.write_text("# Changed content\n")
                    if record_state == "missing":
                        record.unlink()
                    else:
                        timestamp = source.stat().st_mtime_ns - 1_000_000_000
                        os.utime(record, ns=(timestamp, timestamp))
                    ready.unlink(missing_ok=True)
                    release.unlink(missing_ok=True)
                    converter.write_text(
                        '#!/usr/bin/env bash\n'
                        ': > converter-ready\n'
                        'while [[ ! -e converter-release ]]; do sleep 0.05; done\n'
                        'exit 1\n'
                    )
                    converter.chmod(0o755)
                    builder = subprocess.Popen(
                        ["bin/gen-top-html.sh", "-v", "1", "about"],
                        cwd=self.root, env=self.env, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                    )
                    try:
                        deadline = time.monotonic() + 15
                        while not ready.exists() and builder.poll() is None and time.monotonic() < deadline:
                            time.sleep(0.05)
                        self.assertTrue(ready.exists(), "generator did not reach the converter")
                        self.assertTrue(marker.exists())
                        signed = subprocess.run(
                            ["bash", "bin/html-signatures.sh", mode], cwd=self.root,
                            env=self.env, capture_output=True, text=True,
                        )
                        self.assertNotEqual(signed.returncode, 0)
                        self.assertIn("build marker", signed.stderr)
                        self.assertTrue(marker.exists())
                        self.assertFalse(record.exists())
                    finally:
                        release.touch()
                        _, stderr = builder.communicate(timeout=20)
                    self.assertNotEqual(builder.returncode, 0, stderr.decode())
                    self.assertFalse(marker.exists())
                    self.assertFalse(record.exists())
                    self.assertEqual(output.read_bytes(), old_html)
                    converter.write_bytes(original_converter)
                    self.generate("-v", "1", "-Q")
                    self.assertNotEqual(output.read_bytes(), old_html)

    def test_signalled_generator_keeps_marker_until_manual_recovery(self):
        """A converter surviving a signal cannot race a signature writer."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        self.generate("-v", "1")
        converter = self.root / "bin/md2html.sh"
        original_converter = converter.read_bytes()
        (self.root / "about.md").write_text("# Changed after the first build\n")
        ready = self.root / "converter-ready"
        release = self.root / "converter-release"
        finished = self.root / "converter-finished"
        marker = self.root / ".quick-html-cache/about.html.sig.pending"
        record = self.root / ".quick-html-cache/about.html.sig"
        converter.write_text(
            '#!/usr/bin/env bash\n'
            ': > converter-ready\n'
            'while [[ ! -e converter-release ]]; do sleep 0.05; done\n'
            ': > converter-finished\n'
            'exit 1\n'
        )
        converter.chmod(0o755)
        builder = subprocess.Popen(
            ["bin/gen-top-html.sh", "-v", "1", "about"], cwd=self.root, env=self.env,
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
        try:
            deadline = time.monotonic() + 15
            while not ready.exists() and builder.poll() is None and time.monotonic() < deadline:
                time.sleep(0.05)
            self.assertTrue(ready.exists(), "generator did not reach the converter")
            os.kill(builder.pid, signal.SIGTERM)
            time.sleep(0.2)
            self.assertTrue(marker.exists())
            for mode in ("all", "missing"):
                signed = subprocess.run(
                    ["bash", "bin/html-signatures.sh", mode], cwd=self.root,
                    env=self.env, capture_output=True, text=True,
                )
                self.assertNotEqual(signed.returncode, 0)
                self.assertTrue(marker.exists())
        finally:
            release.touch()
            builder.wait(timeout=20)
            deadline = time.monotonic() + 15
            while not finished.exists() and time.monotonic() < deadline:
                time.sleep(0.05)
        self.assertTrue(finished.exists(), "converter did not stop")
        self.assertNotEqual(builder.returncode, 0)
        self.assertTrue(marker.exists())
        converter.write_bytes(original_converter)
        cleaned = subprocess.run(
            ["python3", "bin/html-locks.py", "cleanup"], cwd=self.root,
            env=self.env, capture_output=True, text=True,
        )
        self.assertEqual(cleaned.returncode, 0, cleaned.stderr)
        self.assertFalse(marker.exists())
        self.assertFalse(record.exists())
        self.generate("-v", "1", "-Q")
        self.assertTrue(record.is_file())

    def test_source_change_after_conversion_invalidates_new_signature(self):
        """A source edited before signature publication forces a later rebuild."""
        self.generate("-v", "1")
        converter = self.root / "bin/md2html.sh"
        original = converter.read_bytes()
        real_converter = self.root / "bin/md2html-real.sh"
        real_converter.write_bytes(original)
        real_converter.chmod(0o755)
        ready = self.root / "conversion-ready"
        release = self.root / "conversion-release"
        converter.write_text(
            '#!/usr/bin/env bash\n'
            'bin/md2html-real.sh "$@" || exit $?\n'
            ': > conversion-ready\n'
            'while [[ ! -e conversion-release ]]; do sleep 0.05; done\n'
        )
        converter.chmod(0o755)
        converter_time = converter.stat().st_mtime_ns
        (self.root / ".quick-html-cache/about.html.sig").unlink()
        builder = subprocess.Popen(
            ["bin/gen-top-html.sh", "-v", "1", "about"], cwd=self.root, env=self.env,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        try:
            deadline = time.monotonic() + 20
            while not ready.exists() and builder.poll() is None and time.monotonic() < deadline:
                time.sleep(0.05)
            self.assertTrue(ready.exists(), "conversion did not finish")
            source = self.root / "about.md"
            source.write_text("# Changed after conversion\n")
            marker = self.root / ".quick-html-cache/about.html.sig.pending"
            marker_time = marker.stat().st_mtime_ns
            timestamp = marker_time + 1_000_000
            os.utime(source, ns=(timestamp, timestamp))
            time.sleep(0.1)
        finally:
            release.touch()
            _, stderr = builder.communicate(timeout=20)
        self.assertEqual(builder.returncode, 0, stderr.decode())
        self.assertNotIn(b"Changed after conversion", (self.root / "about.html").read_bytes())
        record = self.root / ".quick-html-cache/about.html.sig"
        self.assertEqual(record.stat().st_mtime_ns, marker_time)
        converter.write_bytes(original)
        os.utime(converter, ns=(converter_time, converter_time))
        self.generate("-v", "1", "-Q")
        self.assertIn(b"Changed after conversion", (self.root / "about.html").read_bytes())

    def test_cache_writes_reject_symlinked_or_replaced_directories(self):
        """Signing and cache operations cannot write through a directory symlink."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        self.generate("-v", "1")
        cache = self.root / ".quick-html-cache"
        cache.rename(self.root / "saved-cache")
        with tempfile.TemporaryDirectory() as external:
            outside = Path(external)
            record = outside / "about.html.sig"
            record.write_text("outside content\n")
            cache.symlink_to(outside, target_is_directory=True)
            result = subprocess.run(
                ["bash", "bin/html-signatures.sh", "all"], cwd=self.root,
                env=self.env, capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(record.read_text(), "outside content\n")
            self.generate("-v", "1", success=False)
            self.assertEqual(record.read_text(), "outside content\n")
            cache.unlink()
            cache.mkdir()
            (cache / "nested").symlink_to(outside, target_is_directory=True)
            result = subprocess.run(
                ["python3", "bin/html_cache.py", "lock", "nested/about.html"],
                cwd=self.root, env=self.env, capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(record.read_text(), "outside content\n")
            (cache / "nested").unlink()
            locked = subprocess.run(
                ["python3", "bin/html_cache.py", "lock", "about.html"], cwd=self.root,
                env=self.env, capture_output=True, text=True, check=True,
            )
            cache.rename(self.root / "locked-cache")
            cache.symlink_to(outside, target_is_directory=True)
            for action in ("write", "remove", "unlock"):
                result = subprocess.run(
                    ["python3", "bin/html_cache.py", action, "about.html", locked.stdout.strip()],
                    cwd=self.root, env=self.env, input="replacement\n", capture_output=True, text=True,
                )
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(record.read_text(), "outside content\n")
            cache.unlink()
            cache.mkdir()
            replacement = cache / "about.html.sig"
            replacement.write_text("replacement directory\n")
            result = subprocess.run(
                ["python3", "bin/html_cache.py", "remove", "about.html", locked.stdout.strip()],
                cwd=self.root, env=self.env, capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("cache directory changed", result.stderr)
            self.assertEqual(replacement.read_text(), "replacement directory\n")

    def test_generator_cannot_invalidate_while_signature_writer_holds_lock(self):
        """A generator cannot remove a record while a signer is using it."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        self.generate("-v", "1")
        record = self.root / ".quick-html-cache/about.html.sig"
        marker = self.root / ".quick-html-cache/about.html.sig.pending"
        before = (record.read_bytes(), record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        ready = self.root / "signer-ready"
        release = self.root / "signer-release"
        shasum = self.root / "clock/shasum"
        shasum.write_text(
            '#!/usr/bin/env bash\n'
            ': > signer-ready\n'
            'while [[ ! -e signer-release ]]; do sleep 0.05; done\n'
            'exec "$REAL_SHASUM" "$@"\n'
        )
        shasum.chmod(0o755)
        sign_env = self.env.copy()
        sign_env["REAL_SHASUM"] = shutil.which("shasum")
        signer = subprocess.Popen(
            ["bash", "bin/html-signatures.sh", "all"], cwd=self.root, env=sign_env,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
        )
        try:
            deadline = time.monotonic() + 15
            while not ready.exists() and signer.poll() is None and time.monotonic() < deadline:
                time.sleep(0.05)
            self.assertTrue(ready.exists(), "signer did not reach fingerprinting")
            self.assertTrue(marker.exists())
            blocked = self.generate("-v", "1", success=False)
            self.assertIn(b"build marker", blocked.stderr)
            self.assertTrue(marker.exists())
            self.assertEqual(
                (record.read_bytes(), record.stat().st_mtime_ns, record.stat().st_ctime_ns), before
            )
        finally:
            release.touch()
            _, stderr = signer.communicate(timeout=20)
        self.assertEqual(signer.returncode, 0, stderr)
        self.assertFalse(marker.exists())
        self.assertTrue(record.is_file())

    def test_orphan_cleanup_respects_interrupted_marker(self):
        """Do not remove an orphan record while its marker is present."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        cache = self.root / ".quick-html-cache"
        cache.mkdir()
        record = cache / "obsolete.html.sig"
        marker = cache / "obsolete.html.sig.pending"
        record.write_text("orphan\n")
        marker.touch()
        for mode in ("all", "missing"):
            result = subprocess.run(
                ["bash", "bin/html-signatures.sh", mode], cwd=self.root,
                env=self.env, capture_output=True, text=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("build marker", result.stderr)
            self.assertEqual(record.read_text(), "orphan\n")
            self.assertTrue(marker.exists())
        marker.unlink()
        result = subprocess.run(
            ["bash", "bin/html-signatures.sh", "missing"], cwd=self.root,
            env=self.env, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(record.exists())

    def test_check_sig_reports_missing_stale_and_orphan_records(self):
        """Check all page kinds without modifying HTML or cache records."""
        year = self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        (self.root / ".allyear").write_text("1984/anonymous\n")
        (year / ".year").write_text("1984/anonymous\n")
        (year / "1984.tar.bz2").write_bytes(b"fixture")
        (year / "rules.md").write_text("# Rules\n")
        (year / "anonymous/details.md").write_text("# Details\n")
        shutil.copyfile(HELPER.parent.parent / "author/Anonymous_1984.json",
                        self.root / "author/Anonymous_1984.json")
        generator = self.root / "bin/gen-top-html.sh"
        generator.write_text("".join(
            line for line in generator.read_text().splitlines(keepends=True)
            if not line.startswith("TOP_MD_SET+=") or line == 'TOP_MD_SET+=("about")\n'
        ))
        shutil.copyfile(HELPER.parent.parent / "Makefile", self.root / "Makefile")
        (self.root / "template").mkdir()
        shutil.copyfile(HELPER.parent.parent / "template/var.mk", self.root / "template/var.mk")
        pages = ("about.html", "authors.html", "location.html", "years.html",
                 "1984/index.html", "1984/anonymous/index.html", "1984/rules.html",
                 "1984/anonymous/details.html")
        for name in pages:
            (self.root / name).write_text(f"fixture: {name}\n")

        def run(*args):
            return subprocess.run(
                ["make", *args], cwd=self.root, env=self.env, capture_output=True, text=True,
            )

        def mismatches(result):
            output = result.stdout.split("do not match their .sig file starts below", 1)[1]
            output = output.split("do not match their .sig file ends above", 1)[0]
            return {line for line in output.splitlines() if line.endswith(".html")}

        signed = run("sig")
        self.assertEqual(signed.returncode, 0, signed.stderr)
        records = [self.root / f".quick-html-cache/{name}.sig" for name in pages]
        before = {path: (path.read_bytes(), path.stat().st_mtime_ns, path.stat().st_ctime_ns)
                  for path in [*(self.root / name for name in pages), *records]}
        result = run("check_sig")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("No .sig errors found", result.stdout)
        self.assertEqual(before, {
            path: (path.read_bytes(), path.stat().st_mtime_ns, path.stat().st_ctime_ns)
            for path in before
        })

        # Match the generator-specific dependency lists, not just page hashes.
        author = self.root / "author/Anonymous_1984.json"
        author_time = author.stat().st_mtime_ns
        future = max(record.stat().st_mtime_ns for record in records) + 2_000_000_000
        os.utime(author, ns=(future, future))
        result = run("check_sig")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(mismatches(result), {
            "authors.html", "location.html", "1984/anonymous/index.html",
        })
        os.utime(author, ns=(author_time, author_time))
        for source, output in (
            (year / "rules.md", "1984/rules.html"),
            (year / "anonymous/details.md", "1984/anonymous/details.html"),
        ):
            previous = source.stat().st_mtime_ns
            os.utime(source, ns=(future, future))
            result = run("check_sig")
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(mismatches(result), {output})
            os.utime(source, ns=(previous, previous))

        output = self.root / "about.html"
        original = output.read_bytes()
        output.write_text("changed HTML\n")
        result = run("check_sig")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("\nabout.html\n", result.stdout)
        output.write_bytes(original)
        pending = self.root / ".quick-html-cache/about.html.sig.pending"
        pending.touch()
        result = run("check_sig")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("\nabout.html\n", result.stdout)
        self.assertTrue(pending.exists())
        pending.unlink()

        # A newer prerequisite makes the record stale even when HTML matches.
        record_time = records[0].stat().st_mtime_ns
        os.utime(self.root / "about.md", ns=(record_time + 2_000_000_000,) * 2)
        result = run("check_sig")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("\nabout.html\n", result.stdout)

        # Missing HTML with a record and orphan records are mismatches; a
        # missing record is listed separately even if its HTML is also missing.
        (self.root / "about.html").unlink()
        (self.root / "1984/index.html").unlink()
        records[4].unlink()
        records[5].unlink()
        orphan = self.root / ".quick-html-cache/obsolete.html.sig"
        orphan.write_text("orphan\n")
        result = run("check_sig")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("do not match their .sig file starts below", result.stdout,
                      result.stdout + result.stderr)
        mismatch = result.stdout.split("do not match their .sig file starts below", 1)[1]
        mismatch = mismatch.split("do not match their .sig file ends above", 1)[0]
        missing = result.stdout.split("missing .sig files starts below", 1)[1]
        missing = missing.split("missing .sig files ends above", 1)[0]
        self.assertIn("\nabout.html\n", mismatch)
        self.assertIn("\nobsolete.html\n", mismatch)
        self.assertIn("\n1984/index.html\n", missing)
        self.assertIn("\n1984/anonymous/index.html\n", missing)
        self.assertTrue(orphan.exists())
        self.assertTrue(records[0].exists())

    def test_signature_rejects_unsafe_entry_paths(self):
        """Do not traverse out of the site through a malformed year manifest."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        (self.root / "1984/.year").write_text("1984/../../outside\n")
        result = subprocess.run(
            ["bash", "bin/html-signatures.sh", "missing"], cwd=self.root,
            env=self.env, capture_output=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(b"unsafe entry directory", result.stderr)

    def test_top_and_status_generators_agree(self):
        """Do not alternate status.html between two different default taglines."""
        repo = HELPER.parent.parent
        for name in ("status.md", "status.json"):
            shutil.copyfile(repo / name, self.root / name)
        result = subprocess.run(
            ["bin/md2html.sh", "-v", "1", "-t", "bin/gen-status.sh",
             "-U", "https://www.ioccc.org/status.html", "-D", "./",
             "--", "status.md", "status.html"],
            cwd=self.root, env=self.env, capture_output=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        output = self.root / "status.html"
        before = output.stat().st_mtime_ns
        content = output.read_text()
        self.generate("-v", "1", page="status")
        self.assertMultiLineEqual(output.read_text(), content)
        self.assertEqual(output.stat().st_mtime_ns, before)

    def test_status_generation_locks_pages_through_failed_conversion(self):
        """Signers cannot certify old status or rules HTML during a rebuild."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        repo = HELPER.parent.parent
        for name in ("status.md", "status.json", "news.md"):
            shutil.copyfile(repo / name, self.root / name)
        (self.root / "next").mkdir()
        shutil.copyfile(repo / "next/rules.md", self.root / "next/rules.md")
        converter = self.root / "bin/md2html.sh"
        original = converter.read_bytes()
        real_converter = self.root / "bin/md2html-real.sh"
        real_converter.write_bytes(original)
        real_converter.chmod(0o755)
        ready = self.root / "status-converter-ready"
        release = self.root / "status-converter-release"

        for output, contest in (("status.html", "open"), ("next/rules.html", "judging")):
            with self.subTest(output=output):
                converter.write_bytes(original)
                initial = subprocess.run(
                    ["bin/gen-status.sh", "-v", "1", "pending"], cwd=self.root,
                    env=self.env, capture_output=True, text=True,
                )
                self.assertEqual(initial.returncode, 0, initial.stderr)
                self.generate("-v", "1", page="status")
                self.generate("-v", "1", page="next/rules")
                old_html = (self.root / output).read_bytes()
                record = self.root / f".quick-html-cache/{output}.sig"
                marker = self.root / f".quick-html-cache/{output}.sig.pending"
                ready.unlink(missing_ok=True)
                release.unlink(missing_ok=True)
                converter.write_text(
                    '#!/usr/bin/env bash\n'
                    'for arg in "$@"; do last="$arg"; done\n'
                    'if [[ $last == "$BLOCK_OUTPUT" ]]; then\n'
                    '    : > status-converter-ready\n'
                    '    while [[ ! -e status-converter-release ]]; do sleep 0.05; done\n'
                    '    exit 1\n'
                    'fi\n'
                    'exec bin/md2html-real.sh "$@"\n'
                )
                converter.chmod(0o755)
                env = self.env.copy()
                env["BLOCK_OUTPUT"] = output
                builder = subprocess.Popen(
                    ["bin/gen-status.sh", "-v", "1", contest], cwd=self.root, env=env,
                    stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                )
                try:
                    deadline = time.monotonic() + 20
                    while not ready.exists() and builder.poll() is None and time.monotonic() < deadline:
                        time.sleep(0.05)
                    self.assertTrue(ready.exists(), f"did not reach conversion of {output}")
                    self.assertTrue(marker.exists())
                    for mode in ("all", "missing"):
                        signed = subprocess.run(
                            ["bash", "bin/html-signatures.sh", mode], cwd=self.root,
                            env=self.env, capture_output=True, text=True,
                        )
                        self.assertNotEqual(signed.returncode, 0)
                        self.assertIn("build marker", signed.stderr)
                finally:
                    release.touch()
                    _, stderr = builder.communicate(timeout=20)
                self.assertNotEqual(builder.returncode, 0, stderr.decode())
                self.assertFalse(marker.exists())
                self.assertFalse(record.exists())
                self.assertEqual((self.root / output).read_bytes(), old_html)
                converter.write_bytes(original)
                self.generate("-v", "1", "-Q", page=output[:-5])
                self.assertTrue(record.is_file())

    def test_unchanged_status_generation_preserves_html_and_signature(self):
        """A successful unchanged status rebuild leaves its valid record alone."""
        self.prepare_year()
        (self.root / ".top").write_text("1984\n")
        repo = HELPER.parent.parent
        for name in ("status.md", "status.json", "news.md"):
            shutil.copyfile(repo / name, self.root / name)
        (self.root / "next").mkdir()
        shutil.copyfile(repo / "next/rules.md", self.root / "next/rules.md")

        def generate_status():
            result = subprocess.run(
                ["bin/gen-status.sh", "-v", "1", "pending"], cwd=self.root,
                env=self.env, capture_output=True, text=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr)

        generate_status()
        output = self.root / "status.html"
        record = self.root / ".quick-html-cache/status.html.sig"
        # The first run may update status.json after taking its lock, so the
        # conservative build-start timestamp requires one refresh.
        generate_status()
        before = (output.stat().st_mtime_ns, record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        generate_status()
        after = (output.stat().st_mtime_ns, record.stat().st_mtime_ns, record.stat().st_ctime_ns)
        self.assertEqual(after, before)


if __name__ == "__main__":
    unittest.main()
