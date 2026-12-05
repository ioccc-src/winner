#!/usr/bin/env awk
#
# subst.entry-navbar.awk - output entry navbar substitutions
#
# Copyright (c) 2024-2026 by Landon Curt Noll.  All Rights Reserved.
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
#
# This tool is usually invoked from the bin/subst.entry-index.sh output tool.
# That tool, in turn, is usually invoked by:
#
#	-o bin/subst.entry-index.sh
#
# IMPORTANT: Each command line option / argument MUST be printed on a separate line!
#
# usage:
#
#	awk -v entry_path=YYYY/dir -f bin/subst.entry-navbar.awk YYYY/.year
#
# usage:
#
#	awk -v entry_path=YYYY/dir -f bin/subst.entry-navbar.awk .allyear
#
# where:
#
#	YYYY	IOCCC year or mock
#	dir	name of entry directory under YYYY

BEGIN {

    # setup
    #
    VERSION="1.4.3 2026-12-04"
    NAME = "subst.entry-navbar.awk"
    process_next_line = 0;	# 1 ==> we found our entry_path, now process the next line
    found_entry_path = 0;	# 1 ==> we found our entry_path
    prev_line = "";		# the previous YYYY/dir line
    navbar_phase = "mid";	# navbar name to use (-H navbar=navbar_phase)
    parse_error = 0;		# preserve malformed input errors in END

    # error if entry_path is not set via -v entry_path=YYYY/dir
    #
    if (length(entry_path) == 0) {
	exit 210;	# use 210 to match length(entry_path) == 0 error in the END section
    }

    # determine entry_path_year and entry_path_dir
    #
    len = split(entry_path, file, "/");
    if (len != 2 || entry_path !~ /^[^\/]+\/[^\/]+$/) {
	exit 211;	# use 211 to match len != 2 error in the END section
    }
    entry_path_year = file[1];
    entry_path_dir = file[2];
}

# process YYYY/dir lines
#
$0 ~ /^[^\/]+\/[^\/]+$/ {

    # split line into year (file[1]) and dir (file[2])
    #
    len = split($0, file, "/");
    if (len != 2) {
	# ERROR: invalid split of a YYYY/dir line
	print "-e";
	print "'invalid split of:", $0, "expected 2 part, found:", len "'";
	print "-E";
	print "212";
	parse_error = 212;
	exit 212;
    }
    year = file[1];
    dir = file[2];

    # if we need the line after we found our entry_path
    #
    if (process_next_line) {

	# process the line after we found our entry_path
	#
	# report the previous entry for this year
	if (year == entry_path_year) {
	    print "-s";
	    print "RIGHT_LINK=../" dir "/index.html";
	} else {
	    print "-s";
	    print "RIGHT_LINK=../../" year "/" dir "/index.html";
	}
	print "-s";
	print "RIGHT_TEXT=" year "/" dir;
	process_next_line = 0;

    # if we found our entry_path
    #
    } else if (entry_path == $0) {

	# in case our our entry_path is the 1st line
	#
	if (NR == 1) {
	    # no previous line entry_path is the 1st line
	    navbar_phase = "first";
	}

	# process the previous YYYY/dir line with this match
	#
	if (prev_line) {

	    # split previous line into year (file[1]) and dir (file[2])
	    #
	    prev_len = split(prev_line, file, "/");
	    if (prev_len != 2) {
		# ERROR: invalid split of a previous YYYY/dir line
		print "-e";
		print "'invalid split of:", prev_line "expected 2 part, found:", prev_len "'";
		print "-E";
		print "213";
		parse_error = 213;
		exit 213;
	    }
	    prev_year = file[1];
	    prev_dir = file[2];

	    # report the next entry for this year
	    if (prev_year == entry_path_year) {
		print "-s";
		print "LEFT_LINK=../" prev_dir "/index.html";
	    } else {
		print "-s";
		print "LEFT_LINK=../../" prev_year "/" prev_dir "/index.html";
	    }
	    print "-s";
	    print "LEFT_TEXT=" prev_year "/" prev_dir;
	}

	# process our found entry_path
	#
	# report up link top year index.html
	print "-s";
	print "UP_LINK=../index.html";
	print "-s";
	print "UP_TEXT=" year;
	process_next_line = 1;
	found_entry_path = 1;
    }

    # save the line as the next previous line
    #
    prev_line = $0;
}

# report any non-YYYY/dir line
#
$0 !~ /^[^\/]+\/[^\/]+$/ {

    # bogus line found
    print "-e";
    print "'found a non-YYYY/dir line in", ARGV[1] ":", $0 "'";
    print "-E";
    print "214";
    parse_error = 214;
    exit 214;
}

END {

    # Do not emit a successful navbar after a malformed input line.
    #
    if (parse_error) {
	exit parse_error;
    }

    # error if entry_path is not set via -v entry_path=YYYY/dir
    #
    if (length(entry_path) == 0) {
	print "-e";
	print "ERROR:", NAME ": entry_path variable not set, call with -v entry_path=YYYY/dir";
	print "-E";
	print "210";		# use 210 to match length(entry_path) == 0 error in the BEGIN section
	exit 210;		# use 210 to match length(entry_path) == 0 error in the BEGIN section
    }

    # error if entry_path_year and entry_path_dir
    #
    len = split(entry_path, file, "/");
    if (len != 2 || entry_path !~ /^[^\/]+\/[^\/]+$/) {
	# ERROR: invalid split of a YYYY/dir line
	print "-e";
	print "'invalid split of entry_path:", entry_path, "expected 2 part, found:", len "'";
	print "-E";
	print "211";
	exit 211;
    }

    # case: we did not find our entry_path
    #
    if (!found_entry_path) {
	# ERROR: entry_path was not found
	print "-e";
	print "'" NAME ": did not find in:", ARGV[1], "entry_path:", entry_path "'";
	print "-E";
	print "215";
	exit 215;

    } else if (process_next_line) {
	# no next line entry_path is the last line
	navbar_phase = "last";
    }

    # output the navbar phase name
    #
    print "-H";
    print "navbar=" navbar_phase;
}
