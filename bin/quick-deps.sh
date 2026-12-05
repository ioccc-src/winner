#!/usr/bin/env bash
#
# quick-deps.sh - check the inputs of a generated Markdown page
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
# Source this file from the repository top directory. quick_html_current takes
# the HTML output, the Markdown name used to select md2html.cfg, and any
# additional generator-specific inputs. An output is current only when its
# inputs are not newer than its build record and the record matches its content and the
# current generation options and copyright date range.
#
# This helper is sourced: keep its version separate from the caller's VERSION.
# shellcheck disable=SC2034 # Available to callers that need the helper version.
QUICK_DEPS_VERSION="1.4.0 2026-12-04"
QUICK_HTML_PENDING=""
QUICK_HTML_GENERATOR=""
QUICK_HTML_PRESERVE=""
QUICK_HTML_INVALIDATE_ON_ABORT=""
QUICK_HTML_CACHE_ID=""
QUICK_HTML_ABANDONED=""
QUICK_HTML_AUTHOR_FILES=()
QUICK_HTML_TRACK_AUTHORS=""

function quick_html_authors_unchanged
{
    local -a current=("${AUTHOR_DIR:-author}"/*.json)
    local i
    [[ ${#current[@]} -eq ${#QUICK_HTML_AUTHOR_FILES[@]} ]] || return 1
    for ((i=0; i<${#current[@]}; ++i)); do
	[[ ${current[i]} == "${QUICK_HTML_AUTHOR_FILES[i]}" ]] || return 1
    done
}

# Hash the generator context and current output bytes, printing the digest.
# Arguments are the output path and the Markdown configuration match. The
# record is not a hash of the source files: their modification times are
# checked separately by quick_html_current.
#
function quick_html_fingerprint
{
    local output="$1" match="$2" source_dir date_range year fingerprint generator="${QUICK_HTML_GENERATOR:-$0}"
    local LC_ALL=C
    local -a author_files=()
    # The full and quick entry generators pass equivalent arguments to md2html.
    case "$generator" in
	*/readme2index.sh) generator="${generator%readme2index.sh}quick-readme2index.sh" ;;
	*) ;;
    esac
    # Track author membership without depending on directory timestamps, which
    # also change when unrelated temporary files are created and removed.
    case "$generator" in
	*/gen-authors.sh|*/gen-location.sh) author_files=("${AUTHOR_DIR:-author}"/*.json) ;;
	*) ;;
    esac
    source_dir="${match%/*}"
    [[ $source_dir == "$match" ]] && source_dir="."
    # md2html also honors an inherited DATE_RANGE unless a readable file
    # overrides it, even when that file is empty.
    date_range="${DATE_RANGE-}"
    if [[ -f $source_dir/.date-range && -r $source_dir/.date-range ]]; then
	date_range=$(< "$source_dir/.date-range")
    fi
    # subst.default.sh supplies THIS_YEAR, NEXT_YEAR, and LAST_YEAR even when
    # the copyright range is fixed, so a year change is always significant.
    year=$(date '+%Y') || { echo "quick-deps.sh: ERROR: cannot determine current year" 1>&2; return 1; }
    date_range="${date_range:-1984-$year}"
    fingerprint=$(
	set -o pipefail
	# TOOL_OPTION is supplied by the calling generator.
	# shellcheck disable=SC2154
	{ printf '%s\0' "$generator" "$match" "${DOCROOT_SLASH-}" "${SITE_URL-}" "${TAGLINE-}" \
	    "$date_range" "$year" "${TOOL_OPTION[@]}" "${author_files[@]}" && cat "$output"; } | shasum -a 256
    ) || { echo "quick-deps.sh: ERROR: cannot fingerprint $output" 1>&2; return 1; }
    printf '%s\n' "${fingerprint%% *}"
}

# Acquire the per-output marker atomically. Both generators and signature
# writers must hold it until their record operation has completed.
function quick_html_lock
{
    local record=".quick-html-cache/$1.sig"
    if [[ -n ${QUICK_HTML_PENDING-} ]]; then
	echo "quick-deps.sh: ERROR: another record is already locked: $QUICK_HTML_PENDING" 1>&2
	return 1
    fi
    # A signalled shell may leave a converter running. Keep the marker until
    # an operator confirms that all related processes have stopped.
    trap 'quick_html_abandon; exit 1' HUP INT QUIT TERM
    if ! QUICK_HTML_CACHE_ID=$(python3 bin/html_cache.py lock "$1"); then
	echo "quick-deps.sh: ERROR: cannot acquire build marker for $1: $record.pending" 1>&2
	return 1
    fi
    QUICK_HTML_PENDING="$record.pending"
}

function quick_html_abandon
{
    QUICK_HTML_ABANDONED="true"
    if [[ -n ${QUICK_HTML_PENDING-} ]]; then
	echo "quick-deps.sh: WARNING: leaving build marker after signal: $QUICK_HTML_PENDING" 1>&2
    fi
}

# Release only the marker owned by this process, leaving the record untouched.
function quick_html_unlock
{
    local output
    if [[ -n ${QUICK_HTML_PENDING-} ]]; then
	output="${QUICK_HTML_PENDING#.quick-html-cache/}"
	output="${output%.sig.pending}"
	if ! python3 bin/html_cache.py unlock "$output" "$QUICK_HTML_CACHE_ID"; then
	    echo "quick-deps.sh: ERROR: cannot remove build marker: $QUICK_HTML_PENDING" 1>&2
	    return 1
	fi
	QUICK_HTML_PENDING=""
	QUICK_HTML_CACHE_ID=""
    fi
    QUICK_HTML_PRESERVE=""
    QUICK_HTML_INVALIDATE_ON_ABORT=""
    QUICK_HTML_TRACK_AUTHORS=""
    QUICK_HTML_AUTHOR_FILES=()
}

# Write a record atomically while holding its marker. The captured build year
# must still match before and after fingerprinting.
#
function quick_html_record
{
    local output="$1" match="$2" record=".quick-html-cache/$1.sig" fingerprint recorded year
    if [[ ${QUICK_HTML_PENDING-} != "$record.pending" ]]; then
	echo "quick-deps.sh: ERROR: record is not locked: $output" 1>&2
	return 1
    fi
    year=$(date '+%Y') || { echo "quick-deps.sh: ERROR: cannot determine current year" 1>&2; return 1; }
    if [[ $year != "$QUICK_HTML_BUILD_YEAR" ]]; then
	echo "quick-deps.sh: ERROR: year changed during generation of $output; retry the build" 1>&2
	return 1
    fi
    fingerprint=$(quick_html_fingerprint "$output" "$match") || return 1
    if [[ -n ${QUICK_HTML_TRACK_AUTHORS-} ]] && ! quick_html_authors_unchanged; then
	echo "quick-deps.sh: ERROR: author files changed during generation of $output; retry the build" 1>&2
	return 1
    fi
    year=$(date '+%Y') || { echo "quick-deps.sh: ERROR: cannot determine current year" 1>&2; return 1; }
    if [[ $year != "$QUICK_HTML_BUILD_YEAR" ]]; then
	echo "quick-deps.sh: ERROR: year changed during generation of $output; retry the build" 1>&2
	return 1
    fi
    # A pending marker makes the old record unavailable while the generator
    # runs. Leave the record completely untouched if it is still valid.
    if [[ -n ${QUICK_HTML_PRESERVE-} ]] &&
       recorded=$(python3 bin/html_cache.py current "$output" "$QUICK_HTML_CACHE_ID") &&
       [[ $recorded == "$fingerprint" ]]; then
	quick_html_unlock || return 1
	return 0
    fi
    if ! printf '%s\n' "$fingerprint" |
	python3 bin/html_cache.py write "$output" "$QUICK_HTML_CACHE_ID"; then
	echo "quick-deps.sh: ERROR: cannot write record for $output" 1>&2
	return 1
    fi
    quick_html_unlock
}

# Invalidate a failed generation while holding its marker. A signature writer
# only releases the marker on failure, preserving any pre-existing record.
function quick_html_abort
{
    local output
    [[ -z ${QUICK_HTML_ABANDONED-} ]] || return 0
    if [[ -n ${QUICK_HTML_PENDING-} ]]; then
	output="${QUICK_HTML_PENDING#.quick-html-cache/}"
	output="${output%.sig.pending}"
	if [[ -n ${QUICK_HTML_INVALIDATE_ON_ABORT-} ]] &&
	   ! python3 bin/html_cache.py remove "$output" "$QUICK_HTML_CACHE_ID"; then
	    echo "quick-deps.sh: ERROR: cannot invalidate interrupted record: $QUICK_HTML_PENDING" 1>&2
	    return 1
	fi
	quick_html_unlock || return 1
    fi
}

# Make the old record unavailable before generating and capture the year.
# A pending marker protects a reusable record until a successful build.
#
function quick_html_invalidate
{
    local output="$1" record=".quick-html-cache/$1.sig"
    quick_html_abort || return 1
    quick_html_lock "$output" || return 1
    QUICK_HTML_INVALIDATE_ON_ABORT="true"
    case "${QUICK_HTML_GENERATOR:-$0}" in
	*/gen-authors.sh|*/gen-location.sh)
	    QUICK_HTML_TRACK_AUTHORS="true"
	    QUICK_HTML_AUTHOR_FILES=("${AUTHOR_DIR:-author}"/*.json)
	    ;;
	*) ;;
    esac
    # Optional arguments are the exact quick_html_current arguments. A valid
    # previous record remains untouched after an identical forced build.
    if (( $# >= 2 )) && quick_html_current "$@"; then
	QUICK_HTML_PRESERVE="true"
    else
	python3 bin/html_cache.py remove "$output" "$QUICK_HTML_CACHE_ID" || {
	    echo "quick-deps.sh: ERROR: cannot invalidate record for $output" 1>&2
	    return 1
	}
    fi
    QUICK_HTML_BUILD_YEAR=$(date '+%Y') || {
	echo "quick-deps.sh: ERROR: cannot determine current year" 1>&2
	return 1
    }
}

# Return success only when output, selected prerequisites, and provenance agree.
# Arguments are output, Markdown configuration match, and additional inputs.
# A nonzero return means the caller must regenerate rather than use the cache.
#
function quick_html_current
{
    local output="$1" match="$2" record=".quick-html-cache/$1.sig" output_dir input line option="" active=0 found=0
    local phase value item first="" last="" nav_name fingerprint recorded checked owner="-" i
    local track_authors=""
    local -a inputs=() author_snapshot=() author_now=()
    local -A phases=([top]=default [head]=default [body]=default [topbar]=default
	[header]=default [navbar]=default [before-content]=default
	[after-content]=default [footer]=default [bottom]=default)
    shift 2
    inputs=("$@" bin/quick-deps.sh bin/html_cache.py bin/md2html.sh bin/md2html.cfg
	    bin/pandoc-wrapper.sh .top)
    case "${QUICK_HTML_GENERATOR:-$0}" in
	*/gen-authors.sh|*/gen-location.sh)
	    track_authors="true"
	    author_snapshot=("${AUTHOR_DIR:-author}"/*.json)
	    ;;
	*) ;;
    esac

    [[ -s $output && -f $output && -r bin/md2html.cfg ]] || return 1
    [[ ${QUICK_HTML_PENDING-} == "$record.pending" ]] && owner="$QUICK_HTML_CACHE_ID"
    output_dir="${output%/*}"
    [[ $output_dir == "$output" ]] && output_dir="."
    # A missing optional date-range file is valid; a newer one affects output.
    [[ -e $output_dir/.date-range ]] && inputs+=("$output_dir/.date-range")

    # md2html uses the first matching rule. Record only its selected templates
    # and conversion tools, so an unrelated template does not force a rebuild.
    while IFS= read -r line || [[ -n $line ]]; do
	[[ -z $line || $line =~ ^[[:space:]]*# ]] && continue
	if [[ $line != [[:space:]]* ]]; then
	    (( active )) && break
	    # shellcheck disable=SC2053 # Configuration rules are Bash globs.
	    if [[ $match == $line ]]; then
		[[ $line == '*.md' || $line == '*' ]] && return 1
		active=1
	    fi
	    continue
	fi
	(( active )) || continue
	value="${line#"${line%%[![:space:]]*}"}"
	value="${value%"${value##*[![:space:]]}"}"
	case "$option" in
	    -H) phase="${value%%=*}"; phases["$phase"]="${value#*=}"; option=""; continue ;;
	    -o|-a|-b) [[ $value == . ]] || inputs+=("$value"); option=""; continue ;;
	    *) : ;; # Other options do not select a template or tool.
	esac
	case "$value" in
	    -H|-o|-a|-b) option="$value" ;;
	    *) : ;; # Ignore options unrelated to the tracked inputs.
	esac
    done < bin/md2html.cfg
    (( active )) || return 1

    # Navbar substitution tools choose a phase from the actual year or entry
    # order, overriding the phase selected by the configuration.
    if [[ $match =~ ^[12][0-9]{3}/README\.md$ ]]; then
	nav_name="${match%/README.md}"
	while IFS= read -r item; do
	    [[ -n $first ]] || first="$item"
	    last="$item"
	    [[ $item == "$nav_name" ]] && found=1
	done < .top
	(( found )) || return 1
	phases[navbar]="year.mid"
	[[ $nav_name == "$first" ]] && phases[navbar]="year.first"
	[[ $nav_name == "$last" ]] && phases[navbar]="year.last"
    elif [[ $match =~ ^[12][0-9]{3}/[^/]+/README\.md$ ]]; then
	[[ -r .allyear ]] || return 1
	inputs+=(.allyear)
	nav_name="${match%/README.md}"
	while IFS= read -r item; do
	    [[ -n $first ]] || first="$item"
	    last="$item"
	    [[ $item == "$nav_name" ]] && found=1
	done < .allyear
	(( found )) || return 1
	phases[navbar]="mid"
	[[ $nav_name == "$first" ]] && phases[navbar]="first"
	[[ $nav_name == "$last" ]] && phases[navbar]="last"
    fi

    for phase in "${!phases[@]}"; do
	[[ ${phases[$phase]} == . ]] || inputs+=("inc/$phase.${phases[$phase]}.html")
    done
    recorded=$(python3 bin/html_cache.py current "$output" "$owner" "${inputs[@]}") || return 1
    fingerprint=$(quick_html_fingerprint "$output" "$match") || return 1
    [[ $recorded == "$fingerprint" ]] || return 1
    # Fingerprinting can overlap a forced build. Recheck the marker, record,
    # and prerequisites before accepting the earlier snapshot as a cache hit.
    checked=$(python3 bin/html_cache.py current "$output" "$owner" "${inputs[@]}") || return 1
    [[ $checked == "$recorded" ]] || return 1
    # Re-enumerate author files after fingerprinting; the caller's glob may
    # have been expanded before an author was added or removed.
    fingerprint=$(quick_html_fingerprint "$output" "$match") || return 1
    [[ $recorded == "$fingerprint" ]] || return 1
    checked=$(python3 bin/html_cache.py current "$output" "$owner" "${inputs[@]}") || return 1
    [[ $checked == "$recorded" ]] || return 1
    if [[ -n $track_authors ]]; then
	author_now=("${AUTHOR_DIR:-author}"/*.json)
	[[ ${#author_now[@]} -eq ${#author_snapshot[@]} ]] || return 1
	for ((i=0; i<${#author_now[@]}; ++i)); do
	    [[ ${author_now[i]} == "${author_snapshot[i]}" ]] || return 1
	done
    fi
    return 0
}
