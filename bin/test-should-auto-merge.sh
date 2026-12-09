#!/bin/sh
# Tests for should-auto-merge.sh. Run: sh bin/test-should-auto-merge.sh
set -eu

here=$(dirname "$0")
check="$here/should-auto-merge.sh"
pass=0
fail=0

expect() {
    name=$1
    want=$2
    tier=$3
    enabled=$4
    flagged=$5
    is_fork=$6
    is_draft=$7

    out=$(sh "$check" "$tier" "$enabled" "$flagged" "$is_fork" "$is_draft" 2>&1) &&
        rc=0 || rc=$?
    case $rc in
        0) got=enable ;;
        1) got=leave ;;
        2) got=revoke ;;
        *) got="rc$rc" ;;
    esac

    if [ "$got" = "$want" ]; then
        printf '  ok   %s\n' "$name"
        pass=$((pass + 1))
    else
        printf '  FAIL %s: wanted %s, got %s (%s)\n' "$name" "$want" "$got" "$out"
        fail=$((fail + 1))
    fi
}

#        name                                   want    tier enabled flag  fork  draft

# T0's gate is "CI green", so no flag is needed.
expect "T0 unflagged"                           enable  0    true    false false false
expect "T0 flagged anyway"                      enable  0    true    true  false false

# A fork never auto-merges, at ANY tier, flag or no flag. T0 classifies the
# paths a diff touches, not the person who wrote it.
expect "T0 from a fork"                         revoke  0    true    false true  false
expect "T0 from a fork, flagged"                revoke  0    true    true  true  false
expect "T1 from a fork, flagged"                revoke  1    true    true  true  false
expect "T2 from a fork, flagged"                revoke  2    true    true  true  false
expect "fork status unknown"                    revoke  0    true    true  ""    false

# The flag records the deliberate read T1 and T2 require.
expect "T1 flagged"                             enable  1    true    true  false false
expect "T2 flagged"                             enable  2    true    true  false false
expect "T1 unflagged"                           revoke  1    true    false false false
expect "T2 unflagged"                           revoke  2    true    false false false

# Revoking is the point: these are states a pull request reaches AFTER being
# eligible -- the tier rising on a new commit, or the flag being taken off.
expect "was T0, now T1 unflagged"               revoke  1    true    false false false
expect "flag withdrawn on a T2"                 revoke  2    true    false false false

# Drafts wait.
expect "T0 draft"                               revoke  0    true    false false true
expect "T2 flagged but draft"                   revoke  2    true    true  false true
expect "draft status unknown"                   revoke  0    true    false false ""

# Opted out means hands off: auto-merge may have been set by hand.
expect "T0 not opted in"                        leave   0    false   false false false
expect "T2 flagged, not opted in"               leave   2    false   true  false false

# Only the exact string "true" is consent, for either switch.
expect "opt-in spelled True"                    leave   0    True    false false false
expect "opt-in spelled 1"                       leave   0    1       false false false
expect "opt-in empty"                           leave   0    ""      false false false
expect "flag spelled True on a T2"              revoke  2    true    True  false false
expect "flag spelled 1 on a T2"                 revoke  2    true    1     false false

# A tier the classifier never emits must not fall through to a merge.
expect "unknown tier, flagged"                  revoke  9    true    true  false false
expect "empty tier, flagged"                    revoke  ""   true    true  false false

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
