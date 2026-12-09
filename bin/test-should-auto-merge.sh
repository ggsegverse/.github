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
    is_fork=$5
    is_draft=$6

    out=$(sh "$check" "$tier" "$enabled" "$is_fork" "$is_draft" 2>&1) && rc=0 || rc=$?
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

#        name                              want    tier enabled fork  draft
expect "T0 opted in"                       enable  0    true    false false
expect "T0 not opted in"                   leave   0    false   false false
expect "T0 from a fork"                    leave   0    true    true  false
expect "T0 draft"                          leave   0    true    false true
expect "T0 fork and draft"                 leave   0    true    true  true

# The hole this closes: a T0 pull request that grows a T2 commit after
# auto-merge was enabled must have it taken away again.
expect "T1 revokes"                        revoke  1    true    false false
expect "T2 revokes"                        revoke  2    true    false false
expect "T2 revokes even on a draft"        revoke  2    true    false true
expect "T2 revokes even from a fork"       revoke  2    true    true  false

# Opted out means hands off: the maintainer may have enabled it by hand.
expect "T1 not opted in, left alone"       leave   1    false   false false
expect "T2 not opted in, left alone"       leave   2    false   false false

# Only the exact string "true" is consent.
expect "enabled is empty"                  leave   0    ""      false false
expect "enabled is True"                   leave   0    True    false false
expect "enabled is 1"                      leave   0    1       false false

# Unknown values never reach a merge.
expect "fork status unknown"               leave   0    true    ""    false
expect "draft status unknown"              leave   0    true    false ""
expect "unknown tier revokes"              revoke  9    true    false false
expect "empty tier revokes"                revoke  ""   true    false false

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
