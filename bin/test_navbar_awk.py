#!/usr/bin/env python3
#
# test_navbar_awk.py - test navbar AWK error handling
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
"""Regression tests for navbar AWK error handling."""

import subprocess
import unittest
from pathlib import Path


VERSION = "1.0.3 2026-12-04"
BIN = Path(__file__).resolve().parent


def run_awk(script, variable, data):
    """Run a navbar generator on a small in-memory manifest."""
    return subprocess.run(
        ["awk", "-v", variable, "-f", str(BIN / script)],
        input=data, text=True, capture_output=True, check=False,
    )


class NavbarTest(unittest.TestCase):
    """Malformed inputs must fail rather than emit successful navbar output."""

    def test_year_not_found_is_an_error(self):
        """Reject a requested year that is absent from the year manifest."""
        result = run_awk("subst.year-navbar.awk", "year_arg=2000", "1984\n1985\n")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("did not find", result.stdout)

    def test_invalid_entry_line_is_an_error_even_after_match(self):
        """Do not hide malformed entries encountered after the selected entry."""
        result = run_awk(
            "subst.entry-navbar.awk", "entry_path=1984/mullender",
            "1984/mullender\ninvalid\n",
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("navbar=last", result.stdout)

    def test_empty_entry_path_component_is_an_error(self):
        """Reject entry paths whose directory component is empty."""
        result = run_awk("subst.entry-navbar.awk", "entry_path=1984/", "1984/\n")
        self.assertEqual(result.returncode, 211)

    def test_valid_entry_navbar(self):
        """Generate the middle-entry navbar with the next entry's link."""
        result = run_awk(
            "subst.entry-navbar.awk", "entry_path=1984/mullender",
            "1984/anonymous\n1984/mullender\n1985/shapiro\n",
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("navbar=mid", result.stdout)
        self.assertIn("RIGHT_LINK=../../1985/shapiro/index.html", result.stdout)


if __name__ == "__main__":
    unittest.main()
