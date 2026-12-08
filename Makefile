#!/usr/bin/env make
#
# IOCCC Makefile

################################################################################
#
# IOCCC winning entry code may not work on your system.  What was liked/allowed
# and worked in the past may no longer be liked/allowed or compile/run today.
#
# Bug fixes, corrections and typo fixes are VERY WELCOME.  If you see a problem,
# first check this URL for a list of known bugs and (mis)features of IOCCC entries:
#
#	https://www.ioccc.org/bugs.html
#
# GitHub pull requests are welcome!  Please see the above URL for details.
#
################################################################################
#
# This file is Copyright (c) 2023,2026 by Landon Curt Noll.  All Rights Reserved.
# You are free to share and adapt this file under the terms this license:
#
#	Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)
#
# For more information, see: https://creativecommons.org/licenses/by-sa/4.0/


#############################
# shell used by this Makefile
#############################
#
SHELL= bash

#######################
# common tool locations
#######################
#
include template/var.mk

#################################
# IOCCC website maintenance tulz
#################################

# NOTE: The "tulz" (tools) in this section are intended to be used by those
#	who maintain the official IOCCC site.
#
# The "tulz" paths should be relative to the top directory of the repo.
# We need only list those "tulz" that are invoked directly by the
# "IOCCC website maintenance rulz" section below.

ALL_JFMT= bin/all-jfmt.sh
ALL_RUN= bin/all-run.sh
ALL_YEARS= bin/all-years.sh
BAD_DISPLAY_AS= bin/bad-display-as.sh
CHECK_HTML= bin/check_html.sh
CHK_ENTRY= bin/chk-entry.sh
CSV2ENTRY= bin/csv2entry.sh
ENTRY2CSV= bin/entry2csv.sh
FIND_INVALID_JSON= bin/find-invalid-json.sh
FIND_MISSING_LINKS= bin/find-missing-links.sh
GEN_AUTHORS= bin/gen-authors.sh
GEN_LOCATION= bin/gen-location.sh
GEN_OTHER_HTML= bin/gen-other-html.sh
GEN_SITEMAP= bin/gen-sitemap.sh
GEN_STATUS= bin/gen-status.sh
GEN_TOP_HTML= bin/gen-top-html.sh
GEN_YEAR_INDEX= bin/gen-year-index.sh
GEN_YEARS= bin/gen-years.sh
QUICK_README2INDEX= bin/quick-readme2index.sh
README2INDEX= bin/readme2index.sh
SORT_GITIGNORE= bin/sort.gitignore.sh
TAR_ENTRY= bin/tar-entry.sh
TAR_YEAR= bin/tar-year.sh
UNTAR_ENTRY= bin/untar-entry.sh
UNTAR_YEAR= bin/untar-year.sh


#############
# IOCCC years
#############
#
# BEGIN - DO NOT REMOVE THIS LINE - make new_year uses this line #
YEARS= 1984 1985 1986 1987 1988 1989 1990 1991 1992 1993 1994 1995 1996 \
	1998 2000 2001 2004 2005 2006 2011 2012 2013 2014 2015 2018 2019 2020 \
	2024 2025
# END - DO NOT REMOVE THIS LINE - make new_year also uses this #

###################
# build all entries
###################
#
all:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
	done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

.PHONY: all alt data everything diff_orig_prog diff_prog_orig \
	diff_alt_prog diff_prog_alt diff_orig_alt diff_alt_orig \
	clean clobber install clang-format genpath new_year genpath_top

# alternative executable
#
alt:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# data files
#
data:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# both all and alt
#
everything:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


#####################
# make a difference #
#####################
#
# diff orig source and source
#
diff_orig_prog:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# diff source and orig source
#
diff_prog_orig:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# diff alt source and source
#
diff_alt_prog:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# diff source and alt source
#
diff_prog_alt:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# diff orig and alt
#
diff_orig_alt:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    (cd $$i; ${MAKE} $@); \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

diff_alt_orig:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


###############
# utility rules
###############
#
clean:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

clobber:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	${RM} -f .tmp.jfmt-wrapper.sh.JSON_FILE.*
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


#################################
# IOCCC website maintenance rulz
#################################

# NOTE: The rules in this section are intended to be used by those
#	who maintain the official IOCCC site.
#
# These rules make certain assumptions about critical tools that
# must be installed on your system in order to be effective.
# While code sometimes makes tests and issues errors if critical
# tools are not found, those tests are NOT exhaustive.
#
# Finally: The rules in this section are NOT needed if you
#	   simple want to examine, run / test winning IOCCC entries.

.PHONY: help genpath genfilelist all_jfmt lastmod cleanup_locks check_locks \
	quick_sig sig check_sig verify_entry_files gen_authors quick_authors \
	gen_location quick_location gen_years find_missing_links verify_html \
	list_bad_html untracked untracked_all repo_ready repo_ready_all test \
	entry_index gen_top_html gen_next thanks gen_other_html \
	quick_other_html quick_entry_index find_invalid_json gen_year_index \
	quick_year_index quick_www www untar_entry_tarball untar_year_tarball \
	form_entry_tarball form_year_tarball tar gen_status gen_sitemap \
	find_invalid_json sitemap timestamp update csv2entry entry2csv about \
	contact pw_change submit news

# Suggest rules in this section
#
# This may not be much help to people who are not already familiar with
# the tools needed to build the website, but it does print out a friendly
# reminder to those who understand it. For all else, there is "RTFS". :-)
#
help:
	@echo '# Rules for those who wish to expore the winning IOCCC entries:'
	@echo
	@echo 'make clobber             ;: remove all temporary, compiled and constructed files from all winning IOCCC entries'
	@echo 'make all                 ;: compile all winning IOCCC entries'
	@echo
	@echo 'make alt                 ;: compile all alternative executables for winning IOCCC entries'
	@echo 'make everything          ;: make all and make alt'
	@echo
	@echo 'make diff_orig_prog      ;: diff original source and current source'
	@echo 'make diff_prog_orig      ;: diff current source and original source'
	@echo 'make diff_alt_prog       ;: diff alternative source and current source'
	@echo 'make diff_prog_alt       ;: diff current source and alternative source'
	@echo 'make diff_alt_orig       ;: diff alternative source and original source'
	@echo 'make diff_orig_alt       ;: diff original source and alternative source'
	@echo
	@echo '# Rules for IOCCC judges who maintain the repo:'
	@echo
	@echo 'make entry2csv           ;: convert all .entry.json files into 3 CSV files'
	@echo 'make csv2entry           ;: rebuild all all .entry.json files from 3 CSV spreadsheets'
	@echo 'make untar_entry_tarball ;: untar all entry tarballs'
	@echo 'make untar_year_tarball  ;: untar all year level tarballs'
	@echo 'make all_jfmt            ;: convert all entry and author JSON files into canonical form'
	@echo
	@echo 'make lastmod             ;: restore timestamps from a trusted sitemap'
	@echo '                         ;: IMPORTANT: before make cleanup_locks, stop builds first!'
	@echo 'make cleanup_locks       ;: remove HTML build markers, records use with CAUTION!'
	@echo 'make quick_sig           ;: create missing HTML build records - use with CAUTION!'
	@echo 'make sig                 ;: rebuild all HTML build records - use with CAUTION!'
	@echo
	@echo 'make untracked           ;: check repo for untracked files'
	@echo 'make untracked_all       ;: check repo for untracked files, ignoring .gitignore'
	@echo 'make repo_ready          ;: check if the repo is clean'
	@echo 'make repo_ready_all      ;: check if the repo is clean, ignoring .gitignore'
	@echo
	@echo '# Rules for IOCCC judges who maintain the official IOCCC website:'
	@echo
	@echo 'make form_entry_tarball  ;: form all entry compressed tarballs'
	@echo 'make form_year_tarball   ;: form all IOCCC year level compressed tarballs'
	@echo 'make tar                 ;: build all tarballs'
	@echo
	@echo 'make gen_status          ;: generate status.json and status.html'
	@echo 'make gen_sitemap         ;: generate the XML sitemap'
	@echo 'make timestamp           ;: generate things with timestamps (status, sitemap etc.)'
	@echo
	@echo 'make update              ;: update everything in a local copy of the website'
	@echo
	@echo '# Rules for anyone building a local copy of the IOCCC website:'
	@echo
	@echo 'make genpath             ;: form top level .top and .allyear, YYYY level .year and winner .path files'
	@echo 'make genfilelist         ;: generate YYYY level .filelist'
	@echo 'make verify_entry_files  ;: check to be sure all files in all entries exist'
	@echo 'make sort_gitignore      ;: sort .gitignore files according to rules in bin/sgi.sh'
	@echo 'make gen_authors         ;: generate the top level authors.html page'
	@echo 'make quick_authors       ;: build authors.html if out of date with author JSON files'
	@echo 'make gen_location        ;: generate the top level location.html page'
	@echo 'make quick_location      ;: build location.html if out of date with author JSON files'
	@echo 'make gen_years           ;: generate the top level years.html page'
	@echo 'make entry_index         ;: force the build of ALL winner index.html files'
	@echo 'make gen_other_html      ;: build entry HTML files from markdown other than README.md'
	@echo 'make quick_other_html    ;: build entry non-index.html files that might be out of date'
	@echo 'make gen_year_index      ;: generate all year level html files using from markdown files'
	@echo 'make quick_year_index    ;: generate all year level html files when markdown is newer'
	@echo 'make gen_top_html        ;: generate a number of the top level HTML files from markdown'
	@echo 'make gen_next            ;: generate the HTML files in next/'
	@echo 'make quick_entry_index   ;: build winner index.html files that might be out of date'
	@echo
	@echo '# Rules for anyone building specific web pages, a subset of rules mentioned above:'
	@echo
	@echo 'make about               ;: generate about.html'
	@echo 'make bugs                ;: generate bugs.html'
	@echo 'make contact             ;: generate contact.html'
	@echo 'make contributing        ;: generate CONTRIBUTING.html'
	@echo 'make pull_request        ;: generate PULL_REQUEST_TEMPLATE.html'
	@echo 'make faq                 ;: generate faq.html'
	@echo 'make guidelines          ;: generate next/guidelines.hmtl'
	@echo 'make markdown            ;: generate markdown.html'
	@echo 'make news                ;: generate news.html'
	@echo 'make pw_change           ;: generate next/pw-change.html'
	@echo 'make remarks             ;: generate next/remarks.html'
	@echo 'make rules               ;: generate next/rules.hmtl'
	@echo 'make security            ;: generate SECURITY.html'
	@echo 'make social              ;: generate social.html'
	@echo 'make submit              ;: generate next/submit.html'
	@echo 'make thanks              ;: generate thanks-for-help.html'
	@echo
	@echo '# harmless tests for anyone'
	@echo
	@echo 'make tab_check           ;: check tracked markdown files for ASCII tabs'
	@echo 'make find_missing_links  ;: check links in tracked markdown files'
	@echo 'make find_invalid_json   ;; find invalid tracked JSON files'
	@echo 'make verify_display_as   ;; find invalid display_as / display_via_github combos'
	@echo 'make check_locks         ;: report HTML build markers without removing them'
	@echo 'make list_bad_html       ;: list HTML files with errors or warnings'
	@echo 'make verify_html         ;: validate HTML files using vnu, show HTML errors and warnings'
	@echo 'make check_sig           ;: check HTML build records for missing or stale signatures'
	@echo
	@echo 'make test                ;: run the fill collection of mostly harmless tests'
	@echo
	@echo '# Compound make rules for anyoone building a local copy of the IOCCC website:'
	@echo
	@echo 'make quick_www           ;: generate html files more quickly, checking timestamps'
	@echo 'make www                 ;: build html pages for website'


######################################################
# Rules for building a local copy of the IOCCC website
######################################################

# verify that tracked markdown files contain no ASCII tabs
#
tab_check:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@TAB_LIST="$$(${GIT} grep -l -e '	' -- '*.md')"; status=$$?; \
	    if [[ $$status -gt 1 ]]; then \
		echo "$@: ERROR: unable to check tracked markdown files" 1>&2; \
		exit $$status; \
	    fi; \
	    if [[ -n $$TAB_LIST ]]; then \
	        echo "$@: ERROR: ASCII tab found in markdown file(s)" 1>&2 ; \
		echo "$0: Warning: list of offending markdown file(s) starts below" 1>&2 ; \
		echo "$${TAB_LIST}" 1>&2 ; \
		echo "$0: Warning: list of offending markdown file(s) ends above" 1>&2 ; \
		exit 1; \
	    fi
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# form the top level .top and .allyear, YYYY level .year and winner level .path files
#
# IMPORTANT: This file assumes that make clobber was previously done.
#
genpath:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@${MAKE} genpath_top
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@${RM} -f ".allyear.tmp"
	@for i in ${YEARS}; do \
	    cat "$$i/.year"; \
	done | ${SORT} -f -d -u > ".allyear.tmp"
	@if ${CMP} -s ".allyear.tmp" .allyear; then \
	    ${RM} -f ".allyear.tmp"; \
	else \
	    ${MV} -f ".allyear.tmp" .allyear; \
	    ${CHMOD} 0444 .allyear; \
	fi
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate YYYY level .filelist
#
# This rule assumes that a YYYY/README.md will produce a YYYY/index.html file.
# This rule assumes that if there is a YYYY/rules.md then YYYY/rules.html will be created.
# This rule assumes that if there is a YYYY/guidelines.md then YYYY/guidelines.html will be created.
# These html files may be later created or updated by the quick_year_index or gen_year_index rules.
#
# IMPORTANT: .filelist assumes that make clobber was previously done.
#
genfilelist:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    ${RM} -f "$$i/.genfilelist.tmp"; \
	    (${FIND} "$$i" -mindepth 1 -maxdepth 1 -type f -name '*.md' | \
		${SED} -e 's/\.md$$/.html/' -e 's/\/README\.html/\/index.html/'; \
	     ${FIND} "$$i" -mindepth 1 -maxdepth 1 -type f ! -path "$$i/.genfilelist.tmp" \
		    ! -name .DS_Store ! -name '*.swp') | \
	      LANG=C ${SORT} -f -d -u > "$$i/.genfilelist.tmp"; \
	    if ${CMP} -s "$$i/.genfilelist.tmp" "$$i/.filelist"; then \
		${RM} -f "$$i/.genfilelist.tmp"; \
	    else \
		${MV} -f "$$i/.genfilelist.tmp" "$$i/.filelist"; \
		${CHMOD} 0444 "$$i/.filelist"; \
		echo "updated $$i/.filelist"; \
	    fi; \
	done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# be sure that all JSON files are canonical
#
all_jfmt: ${ALL_RUN} ${ALL_JFMT}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_JFMT} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# Restore only unmodified tracked files from a sitemap known to match the
# checkout. Missing files and skipped unsafe paths are reported as errors.
lastmod:
	python3 bin/restore-lastmod.py

# Inspect markers; clear them only after all builds and signers stop.
check_locks:
	@python3 bin/html-locks.py check

cleanup_locks:
	@python3 bin/html-locks.py cleanup

# These targets trust existing HTML. They never generate or modify HTML.
quick_sig:
	bash bin/html-signatures.sh missing

sig:
	bash bin/html-signatures.sh all

# Check records and prerequisites without changing the cache or HTML files.
check_sig:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@bash bin/html-signatures.sh check
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# check to be sure all files in all entries exist
#
verify_entry_files: ${ALL_RUN} ${CHK_ENTRY}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 1 -- ${CHK_ENTRY}
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# sort .gitignore files according to rules in bin/sgi.sh
#
sort_gitignore: ${ALL_RUN} ${SORT_GITIGNORE}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 1 -- ${SORT_GITIGNORE} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate the top level authors.html page using the
# ${GEN_AUTHORS} tool bin/gen-authors.sh.
#
gen_authors: ${GEN_AUTHORS}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_AUTHORS} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='



# build authors.html if it is out of date from any author/author_handle.json file
#
quick_authors: ${GEN_AUTHORS}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_AUTHORS} -v 1 -Q
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate the top level location.html page using the
# ${GEN_LOCATION} tool bin/gen-location.sh.
#
gen_location: ${GEN_LOCATION}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_LOCATION} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# build location.html if it is out of date from any author/author_handle.json file
#
# generate the top level location.html page using the
# ${GEN_LOCATION} tool bin/gen-location.sh.
#
quick_location: ${GEN_LOCATION}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_LOCATION} -v 1 -Q
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate the top level years.html page using the ${GEN_YEARS}
# tool bin/gen-years.sh.
#
gen_years: ${GEN_YEARS}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_YEARS} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# force the build of ALL winner index.html files using
# the ${README2INDEX} tool bin/readme2index.sh
#
entry_index readme2index: ${ALL_RUN} ${README2INDEX}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 3 -- ${README2INDEX} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate a number of the top level HTML files from top level markdown files
#
gen_top_html: ${GEN_TOP_HTML}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_TOP_HTML} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

gen_next: ${GEN_TOP_HTML} next/README.md next/guidelines.md next/rules.md next/register.md next/submit.md next/pw-change.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_TOP_HTML} -v 1 next/README
	${GEN_TOP_HTML} -v 1 next/guidelines
	${GEN_TOP_HTML} -v 1 next/rules
	${GEN_TOP_HTML} -v 1 next/register
	${GEN_TOP_HTML} -v 1 next/remarks
	${GEN_TOP_HTML} -v 1 next/submit
	${GEN_TOP_HTML} -v 1 next/pw-change
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# build entry HTML files, other than README.md to index.html, from markdown
#
gen_other_html: ${GEN_OTHER_HTML}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_OTHER_HTML} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# build entry HTML files from non-README.md markdown files that might be out of date
#
# This rule uses the -Q option of ${GEN_OTHER_HTML}, so that some
# non-README.md markdown files that seem to be up to date (but might
# not be up to date) won't be built.
#
quick_other_html: ${GEN_OTHER_HTML}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_OTHER_HTML} -v 1 -Q
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate year level index.html files using the
# ${GEN_YEAR_INDEX} tool bin/gen-year-index.sh.
#
gen_year_index: ${ALL_YEARS} ${GEN_YEAR_INDEX}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_YEARS} -v 1 -- ${GEN_YEAR_INDEX} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate year level index.html files when year level README.md is newer
#
# generate year level index.html files using the
# ${GEN_YEAR_INDEX} tool bin/gen-year-index.sh.
#
quick_year_index: ${ALL_YEARS} ${GEN_YEAR_INDEX}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_YEARS} -v 1 -Q -- ${GEN_YEAR_INDEX} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# build winner index.html files that might be out of date
#
# This rule uses the ${QUICK_README2INDEX} tool
# bin/quick-readme2index.sh, so some winner
# index.html files that seem to be up to date
# (but might not be up to date) won't be built.
#
quick_entry_index quick_readme2index: ${ALL_RUN} ${QUICK_README2INDEX}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 3 -- ${QUICK_README2INDEX} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# find markdown links to missing local files
#
find_missing_links:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${FIND_MISSING_LINKS} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# find invalid JSON files
#
find_invalid_json:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${FIND_INVALID_JSON} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


# find invalid display_as / display_via_github combos
#
verify_display_as:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 1 -- ${BAD_DISPLAY_AS} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# validate HTML files, excluding the paths in bin/exclude.cfg
#
verify_html:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${CHECK_HTML} -v 1 .
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# list HTML files with errors or warnings, excluding the paths in bin/exclude.cfg
#
list_bad_html:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-=-= HTML files with errors or warnings listed below =-=-=-=-=-='
	@${CHECK_HTML} -l .
	@echo '=-=-=-=-=-= no HTML files with errors or warnings found =-=-=-=-=-='
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# determine if the repo has any untracked files that are not otherwise excluded by .gitignore
#
untracked:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-=-= repo untracked files listed below =-=-=-=-=-='
	@output=$$(${GIT} ls-files --others --exclude-standard) && \
	if [ -n "$$output" ]; then \
	    printf '%s\n' "$$output"; \
	fi
ifneq (${BYPASSS_UNTRACKED_ERROR},1)
	@output=$$(${GIT} ls-files --others --exclude-standard) && \
	if [ -n "$$output" ]; then \
	    printf '\n'; \
	    printf 'To avoid a non-zero exit, use: BYPASSS_UNTRACKED_ERROR=1\n'; \
	    exit 1; \
	fi
endif
	@echo '=-=-=-=-=-= no repo untracked files were found  =-=-=-=-=-='
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# determine if the repo has any untracked files, ignoring .gitignore
#
untracked_all:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-=-= repo untracked files, ignoring .gitignore, listed below =-=-=-=-=-='
	@output=$$(${GIT} ls-files --others) && \
	if [ -n "$$output" ]; then \
	    printf '%s\n' "$$output"; \
	fi
ifneq (${BYPASSS_UNTRACKED_ERROR},1)
	@output=$$(${GIT} status --porcelain --untracked-files=all) && \
	if [ -n "$$output" ]; then \
	    printf '\n'; \
	    printf 'To avoid a non-zero exit, use: BYPASSS_UNTRACKED_ERROR=1\n'; \
	    exit 1; \
	fi
endif
	fi
	@echo '=-=-=-=-=-= no repo untracked files, ignoring .gitignore, were found  =-=-=-=-=-='
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# determine if the repo has any files that make repo unclean that are not otherwise excluded by .gitignore
#
repo_ready:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-=-= files that make repo unclean listed below =-=-=-=-=-='
	@output=$$(${GIT} status --porcelain --untracked-files=all) && \
	if [ -n "$$output" ]; then \
	    printf '%s\n' "$$output"; \
	fi
ifneq (${BYPASSS_REPO_READY_ERROR},1)
	@output=$$(${GIT} status --porcelain --untracked-files=all) && \
	if [ -n "$$output" ]; then \
	    printf '\n'; \
	    printf 'To avoid a non-zero exit, use: BYPASSS_REPO_READY_ERROR=1\n'; \
	    exit 1; \
	fi
endif
	@echo '=-=-=-=-=-= no that cause make repo unclean were found  =-=-=-=-=-='
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# determine if the repo has any that make repo unclean, ignoring .gitignore
#
repo_ready_all:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-=-= files that make repo unclean, ignoring .gitignore, listed below =-=-=-=-=-='
	@output=$$(${GIT} status --porcelain --ignored --untracked-files=all) && \
	if [ -n "$$output" ]; then \
	    printf '%s\n' "$$output"; \
	fi
ifneq (${BYPASSS_REPO_READY_ERROR},1)
	@output=$$(${GIT} status --porcelain --ignored --untracked-files=all) && \
	if [ -n "$$output" ]; then \
	    printf '\n'; \
	    printf 'To avoid a non-zero exit, use: BYPASSS_REPO_READY_ERROR=1\n'; \
	    exit 1; \
	fi
endif
	@echo '=-=-=-=-=-= no files that make repo unclean, ignoring .gitignore, were found  =-=-=-=-=-='
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# convert author_wins.csv, manifest.csv and year_prize.csv CSV files to
# .entry.json files.
#
csv2entry:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${CSV2ENTRY} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# convert .entry.json files to author_wins.csv, manifest.csv and year_prize.csv
# CSV files.
#
entry2csv:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ENTRY2CSV} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# Mostly Harmless tests
#
test:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@${MAKE} check_locks
	@${MAKE} repo_ready
	@${MAKE} tab_check
	@echo '=-=-=-=-= IOCCC begin make genpath =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} genpath >/dev/null
	@echo '=-=-=-=-= IOCCC complete make genpath =-=-=-=-='
	${MAKE} genfilelist
	${MAKE} verify_entry_files
	${MAKE} find_missing_links
	${MAKE} find_invalid_json
	${MAKE} list_bad_html
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


###########################################################################
# Rules for building specific web pages - a subset of rules mentioned above
###########################################################################

.PHONY: about bugs contact faq guidelines markdown rules \
	security social submit thanks

# generate about.html
#
# What is this all about? It is better that you do not decipher what this is all
# about because if anyone ever does discover exactly what the IOCCC is for and
# why it is here, it will instantly disappear and be replaced by something even
# more bizarre and inexplicable!
#
about: ${GEN_TOP_HTML} about.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wonder what this is all about?"
	@${GEN_TOP_HTML} about
	@echo
	@echo "You better not find out, because if you"
	@echo "find out, it will instantly be replaced"
	@echo "by something even more bizarre and"
	@echo "inexplicable!"
	@echo
	@echo "Nobody wants that, do they?"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# Bugs Bunny rule
bugs: ${GEN_TOP_HTML} bugs.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "Shhh. Be vewy vewy quiet."
	@echo "I'm hunting wabbits 🐇 .. and bugs 🪳🪲🦟🐜🐛."
	${GEN_TOP_HTML} bugs
	@echo "Eh, what's up, doc?"
	@echo
	@echo "I'm hunting wabbits 🐇 .. and bugs 🪳🪲🦟🐜🐛"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate contact.html
#
contact: ${GEN_TOP_HTML} contact.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to make contact with the IOCCC Judges?"
	${GEN_TOP_HTML} contact
	@echo
	@echo "I hope you're used to confused aliens!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate CONTRIBUTING.html
#
contributing: ${GEN_TOP_HTML} CONTRIBUTING.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to make a contribution?"
	${GEN_TOP_HTML} CONTRIBUTING
	@echo "Thank you kindly, for your consideration!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate PULL_REQUEST_TEMPLATE.html
#
pull_request: ${GEN_TOP_HTML} PULL_REQUEST_TEMPLATE.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to pull?"
	${GEN_TOP_HTML} PULL_REQUEST_TEMPLATE
	@echo "Thanks in advance for pushing🫸 out the pull 🫷!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

faq: ${GEN_TOP_HTML} faq.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You have a question ⁉️ ?"
	${GEN_TOP_HTML} -v 1 faq
	@echo "Perhaps the FAQ might help!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

guidelines: ${GEN_TOP_HTML} next/guidelines.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_TOP_HTML} -v 1 next/guidelines
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

markdown: ${GEN_TOP_HTML} markdown.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You want to markdown?"
	${GEN_TOP_HTML} markdown
	@echo "Careful that we don't mark down your submission!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

news: gen_status ${GEN_TOP_HTML} news.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "All the IOCCC news 📰 ..."
	${GEN_TOP_HTML} news
	@echo "that's fit browse 💻!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

pw_change: next/pw-change.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "Did your password get breached?"
	${GEN_TOP_HTML} next/pw-change
	@echo "Perhaps you should change your password!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

remarks: ${GEN_TOP_HTML} next/remarks.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@${GEN_TOP_HTML} -v 1 next/remarks
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

rules: ${GEN_TOP_HTML} next/rules.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to change the IOCCC rules?"
	${GEN_TOP_HTML} -v 1 next/rules
	@echo "Be careful you don't break them!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

security: ${GEN_TOP_HTML} SECURITY.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to make IOCCC entries secure?"
	@${GEN_TOP_HTML} SECURITY
	@echo "We also didn't want Pluto 🪐 demoted!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

social: social.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "This rule is sponsored by the Royal Society"
	${GEN_TOP_HTML} social
	@echo "For Putting Things On Top of Other Things"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

submit: next/submit.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "You wish to submit to the IOCCC?"
	${GEN_TOP_HTML} next/submit
	@echo "Be careful, we only have a pet fish 🐟"
	@echo "called Eric, not a service dog 🐕‍🦺!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate thanks-for-help.html
#
# So Long, and Thanks for All the Fish :-)
#
thanks: ${GEN_TOP_HTML} thanks-for-help.md
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "Thanks for all the help ..."
	${GEN_TOP_HTML} thanks-for-help
	@echo "... and thanks for all the fish 🐟🐠🎏 :-)"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


####################################################################
# Compound make rules for building a local copy of the IOCCC website
####################################################################

# do work to build HTML content for the website
#
# This rule uses quick_entry_index, not slow_entry_index, so
# some winner index.html files that seem to be up to date
# (but might not be up to date) won't be built.
#
# Well, short of pushing changes to the GitHub repo, that is.  :-)
#
quick_www:
	@echo '=-=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-=-='
ifneq (${SKIP_CLOBBER},1)
	@echo '=-=-=-=-= IOCCC begin make clobber =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} clobber >/dev/null
	@echo '=-=-=-=-= IOCCC complete make clobber =-=-=-=-='
endif
	@${MAKE} tab_check
	@echo '=-=-=-=-= IOCCC begin make genpath =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} genpath >/dev/null
	@echo '=-=-=-=-= IOCCC complete make genpath =-=-=-=-='
	${MAKE} genfilelist
	${MAKE} sort_gitignore
	${MAKE} all_jfmt
	${MAKE} verify_entry_files
	${MAKE} quick_authors
	${MAKE} quick_location
	${GEN_YEARS} -v 1 -Q
	${MAKE} quick_year_index
	${GEN_TOP_HTML} -v 1 -Q
	${MAKE} quick_entry_index
	${MAKE} quick_other_html
	${MAKE} gen_status
	${MAKE} gen_sitemap
	${MAKE} find_missing_links
	${MAKE} list_bad_html
	@echo '=-=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-=-='

# do everything needed to build HTML content for the website
#
# Well, short of pushing changes to the GitHub repo, that is.  :-)
#
www:
	@echo '=-=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-=-='
	@${MAKE} check_locks
ifneq (${SKIP_CLOBBER},1)
	@echo '=-=-=-=-= IOCCC begin make clobber =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} clobber >/dev/null
	@echo '=-=-=-=-= IOCCC complete make clobber =-=-=-=-='
endif
	@${MAKE} tab_check
	@echo '=-=-=-=-= IOCCC begin make genpath =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} genpath >/dev/null
	@echo '=-=-=-=-= IOCCC complete make genpath =-=-=-=-='
	${MAKE} genfilelist
	${MAKE} sort_gitignore
	${MAKE} all_jfmt
	${MAKE} verify_entry_files
	${MAKE} gen_authors
	${MAKE} gen_location
	${MAKE} gen_years
	${MAKE} gen_year_index
	${MAKE} gen_top_html
	${MAKE} entry_index
	${MAKE} gen_other_html
	${MAKE} gen_status
ifneq (${UPDATE_DEFER_SITEMAP},1)
	${MAKE} gen_sitemap
endif
	${MAKE} find_invalid_json
	${MAKE} find_missing_links
	${MAKE} list_bad_html
	@echo '=-=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-=-='


###########################################################################################
# Rules that are useful only for those IOCCC judges who maintain the official IOCCC website
###########################################################################################

# untar all entry tarballs
#
untar_entry_tarball: ${ALL_RUN}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 3 -- ${UNTAR_ENTRY} -v 1
	${MAKE} verify_entry_files
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# untar all year level tarballs
#
untar_year_tarball: ${ALL_RUN}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_YEARS} -v 3 -- ${UNTAR_YEAR} -v 1
	${MAKE} verify_entry_files
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# form all entry compressed tarballs
#
form_entry_tarball: ${ALL_RUN} ${TAR_ENTRY}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_RUN} -v 3 -- ${TAR_ENTRY} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# form all IOCCC year level compressed tarballs
#
form_year_tarball: ${ALL_YEARS} ${TAR_YEAR}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${ALL_YEARS} -v 3 -- ${TAR_YEAR} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# build all tarballs
#
tar:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
ifneq (${SKIP_CLOBBER},1)
	@echo '=-=-=-=-= IOCCC begin make clobber =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} clobber >/dev/null
	@echo '=-=-=-=-= IOCCC complete make clobber =-=-=-=-='
endif
	@echo '=-=-=-=-= IOCCC begin make genpath =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} genpath >/dev/null
	@echo '=-=-=-=-= IOCCC complete make genpath =-=-=-=-='
	${MAKE} genfilelist
	${MAKE} verify_entry_files
	${MAKE} form_entry_tarball
	${MAKE} form_year_tarball
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate status.json and status.html
#
gen_status: ${GEN_STATUS}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_STATUS} -v 1
	${MAKE} gen_next
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate the XML sitemap
#
gen_sitemap sitemap: ${GEN_SITEMAP}
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${GEN_SITEMAP} -v 1
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# generate things with timestamps
#
timestamp:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	${MAKE} gen_status
	${MAKE} gen_sitemap
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

# update everything on the website
# Defer the sitemap until after tarballs are built; www already generates status.
#
update:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo '=-=-=-=-= IOCCC begin make clobber =-=-=-=-='
	@echo '... hiding verbose output on stdout ...'
	@${MAKE} clobber >/dev/null
	@echo '=-=-=-=-= IOCCC complete make clobber =-=-=-=-='
	${MAKE} test
	${MAKE} www UPDATE_DEFER_SITEMAP=1 SKIP_CLOBBER=1
	${MAKE} form_entry_tarball
	${MAKE} form_year_tarball
	${MAKE} gen_sitemap
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


#############################################################
# NOTE: 'Don't Panic' if you don't understand the stuff below
#############################################################

# add ${NEW_YEAR} to the list of ${YEARS} and output Makefile lines to set updated ${YEARS} value
#
new_year:
	@(echo 'YEARS= '; \
	  (echo ${YEARS} ${NEW_YEAR}) | ${TR} ' ' '\012' | ${SORT} -n -u) | \
	  ${FMT} | ${SED} -e '2,$$s/^/\t/' -e 's/$$/ \\/' -e '$$s/ \\//'

# form the top level .top only
#
genpath_top:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@${RM} -f .tmp.genpath
	@-for i in ${YEARS}; do \
	    echo "$$i" >> .tmp.genpath; \
        done
	${SORT} -n -u .tmp.genpath -o .tmp.genpath;
	@-if ${CMP} -s .tmp.genpath .top; then \
	    ${RM} -f .tmp.genpath; \
	else \
	    ${MV} -f .tmp.genpath .top; \
	    ${CHMOD} 0444 .top; \
	    echo "updated .top"; \
	fi
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


########################
# extended utility rules
########################

.PHONY: indent_clean indent_clobber

# you may be able to misunderstand the source by reading indent.c
#
indent.c:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

indent_clean: clean
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

indent_clobber: indent_clean clobber
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

install:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

clang-format:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


#############################################################
# NOTE: 'Don't Panic' if you don't understand the stuff below
#############################################################


##################
# 1337 hacker rulz
##################

love:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

haste:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

waste:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

maker:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

easter_egg:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@echo "Finding the Easter eggs 🥚 ..."
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo "Found all the Easter eggs 🥚!"
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

sandwich:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='


# The IOCCC resident astronomer states
#
supernova:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

more_magic:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

magic:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

charon:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='

pluto:
	@echo '=-=-=-=-= IOCCC begin ${MAKE} $@ =-=-=-=-='
	@-for i in ${YEARS}; do \
	    if [[ -f $$i/Makefile ]]; then \
		echo "cd $$i; ${MAKE} $@"; \
		(cd $$i; ${MAKE} $@); \
	    else \
		echo "Warning: $$i/Makefile not found, skipping $$i for $@ processing" 1>&2 ; \
	    fi; \
        done
	@echo '=-=-=-=-= IOCCC complete ${MAKE} $@ =-=-=-=-='
