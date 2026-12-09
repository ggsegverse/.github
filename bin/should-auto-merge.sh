#!/bin/sh
# Decide what to do about GitHub auto-merge on a pull request.
#
# Usage: should-auto-merge.sh <tier> <enabled> <is_fork> <is_draft>
#
# Exit status says which action to take; the reason goes to stdout either way,
# so the workflow log explains itself.
#
#   0  enable auto-merge
#   1  leave it as it is
#   2  revoke it
#
# Revoking matters because auto-merge survives a push. A pull request can be
# T0 when it is opened, have auto-merge enabled, and then grow a commit that
# touches DESCRIPTION -- always T2 -- and it would otherwise merge on green
# without the deliberate read that T1 and T2 require.
#
# Every condition must be met explicitly: a missing or unexpected value never
# reads as consent to merge.
#
# Policy: RISK_TIERS.md
set -eu

tier=${1-}
enabled=${2-}
is_fork=${3-}
is_draft=${4-}

# Opted out: this workflow did not enable anything here, so it does not get to
# turn off something the maintainer may have set by hand.
if [ "$enabled" != "true" ]; then
    echo "auto-merge is not enabled for this repository"
    exit 1
fi

# RISK_TIERS.md gives T0 the gate "merge on green CI". T1 and T2 additionally
# require the maintainer's own deliberate read, which the same document calls
# the only human layer there is in a solo-maintained ecosystem. Automating that
# away is a policy amendment, not a configuration change, so it is refused here
# rather than made reachable by a workflow input.
if [ "$tier" != "0" ]; then
    echo "tier T${tier:-?} requires a deliberate read; revoking any auto-merge"
    exit 2
fi

# T0 classifies the paths, not the author. From a fork the diff comes from
# someone without write access, so "only docs and tests changed" is a statement
# about what the files are named, not about what they contain.
if [ "$is_fork" != "false" ]; then
    echo "pull request is from a fork, or its origin is unknown"
    exit 1
fi

if [ "$is_draft" != "false" ]; then
    echo "pull request is a draft, or its readiness is unknown"
    exit 1
fi

echo "tier T0, same-repo, ready for review: eligible for auto-merge"
