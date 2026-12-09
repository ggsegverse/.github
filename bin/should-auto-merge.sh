#!/bin/sh
# Decide what to do about GitHub auto-merge on a pull request.
#
# Usage: should-auto-merge.sh <tier> <enabled> <flagged> <is_fork> <is_draft>
#
# Exit status says which action to take; the reason goes to stdout either way,
# so the workflow log explains itself.
#
#   0  enable auto-merge
#   1  leave it alone
#   2  revoke it
#
# T0's gate in RISK_TIERS.md is "CI green", with no deliberate re-read, so a T0
# pull request needs no flag. T1 and T2 additionally require the maintainer's
# own read of the diff; the merge flag is how that read is recorded, so a
# flagged T1 or T2 may merge on green while an unflagged one may not. The flag
# removes the wait, not the reading.
#
# T2's other obligations -- a green revdep or ecosystem run on the head SHA and
# a written revert path -- are not re-checked here. They are enforced by the
# gate step that runs before this one, which fails the `pr-risk-tier` check,
# and that check has to be a required one for auto-merge to mean anything.
#
# Once a repository opts in, this workflow owns auto-merge there: anything not
# eligible is revoked rather than left, because the ineligible states are ones
# a pull request arrives at *after* being eligible -- the tier rising on a new
# commit, or the flag being taken off. Opted out, it touches nothing.
#
# Every condition must be met explicitly, so a missing or unexpected value
# never reads as consent to merge.
#
# Policy: RISK_TIERS.md
set -eu

tier=${1-}
enabled=${2-}
flagged=${3-}
is_fork=${4-}
is_draft=${5-}

if [ "$enabled" != "true" ]; then
    echo "auto-merge is not enabled for this repository"
    exit 1
fi

case $tier in
    0 | 1 | 2) ;;
    *)
        echo "tier T${tier:-?} is not a tier this policy knows; revoking"
        exit 2
        ;;
esac

# T0 classifies the paths, not the author. From a fork the diff comes from
# someone without write access, so "only docs and tests changed" is a statement
# about what the files are named, not about what they contain. The flag cannot
# stand in for that either: it is applied to the pull request, not written by
# the person who wrote the code.
if [ "$is_fork" != "false" ]; then
    echo "pull request is from a fork, or its origin is unknown; revoking"
    exit 2
fi

if [ "$is_draft" != "false" ]; then
    echo "pull request is a draft, or its readiness is unknown; revoking"
    exit 2
fi

if [ "$tier" = "0" ]; then
    echo "tier T0 merges on green CI and needs no flag: eligible"
    exit 0
fi

if [ "$flagged" != "true" ]; then
    echo "tier T$tier needs the merge flag to record your read of the diff; revoking"
    exit 2
fi

echo "tier T$tier, flagged after a read: eligible"
