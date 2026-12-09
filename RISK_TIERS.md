# Risk Tiers

Organisation-wide policy for every ggsegverse package. Enforced automatically by the
`pr-risk-tier` reusable workflow, which computes the tier from the paths a pull request
changes and labels it `risk:T0`/`risk:T1`/`risk:T2`.

Risk is a property of the diff, not of how confident the author feels. The workflow classifies
by what the change touches and applies the matching gate; **authors do not state a tier in the
pull request**, and nothing reads one from the description.

## T0 — merge on green CI

Documentation, comments, tests only, typo fixes, internal refactors with no behaviour change,
dev-dependency bumps, pkgdown/vignette prose.

**Gate:** CI green. One correctness reviewer locally. No deliberate re-read needed.

Because that gate is just "CI green", it can be left to GitHub: see **Merging on green**
below. T0 needs no flag.

## T1 — green CI plus a deliberate read

New exported function, new argument with a safe default, internal logic changes, new tests for
existing behaviour, CI workflow edits that don't remove a check.

**Gate:** CI green, full `pre-merge-review` fan-out, and you read the diff yourself once with
the PR description closed. If you can't say what it does from the diff alone, it needs better
naming or a comment before it merges.

## T2 — green CI, deliberate read, and a soak

Changes to an exported signature, defaults, or return type. S3/S4 methods. Shipped data under
`data/` or anything in `data-raw/` that regenerates it. `DESCRIPTION` dependencies. Release
commits and version bumps. Removing or weakening a CI check. Anything CRAN sees.

**Gate:** everything in T1, plus:

- `revdep-check` / `ecosystem-check` green
- Merged to main and published to r-universe, then **left there** before it goes to CRAN —
  r-universe is the staged rollout; CRAN is the irreversible one
- A written revert path in the PR

## Always T2 regardless of size

`DESCRIPTION`, `NAMESPACE`, `data-raw/`, `data/`, `R/zzz.R`, `.github/workflows/`, `inst/`,
`src/`, and any diff that adds or removes an `@export` tag.

Individual packages add their own via the workflow's `extra-t2-paths` input — for example an
atlas registry, or `inst/atlases/`.

## Merging on green

A package may let pull requests merge themselves once the required status checks pass, by
passing `enable-auto-merge: true` to its `pr-risk-tier` caller. Off by default. Once on,
that workflow owns auto-merge for the repository: it enables it where it is allowed and
revokes it everywhere else, rather than leaving a stale one in place.

- **T0** merges on green with no flag. Its gate is already only "CI green".
- **T1 and T2** merge on green only when the `automerge` label is on the pull request. The
  label is how your read of the diff is recorded, so the flag removes the *waiting*, not the
  reading: you read it, you flag it, and you do not have to come back 19 minutes later to
  press a button once the ecosystem check finishes.
- **T2's other obligations still apply** and are still machine-checked — a green revdep or
  ecosystem run on the head SHA, and a written revert path. They fail the `pr-risk-tier`
  check, so a T2 that has not met them cannot go green and cannot auto-merge. The r-universe
  soak is a post-merge obligation and is unaffected.
- **A pull request from a fork never auto-merges, at any tier, flagged or not.** T0
  classifies the paths a diff touches, not the person who wrote it, and the flag is applied
  to the pull request rather than written by its author. Fork pull requests get read.
- **Drafts never auto-merge.**

**A push expires the flag.** When new commits land, the label is removed and a comment says
why, because the read it recorded no longer covers what is there. Re-applying it is a second
read, which is the point. Without this the flag would quietly come to mean "I agreed to
something else" — the same failure as an auto-merge surviving a tier change.

Requirements, both of them easy to get wrong:

- A `required_status_checks` rule must exist on the target branch, and `pr-risk-tier /
  risk-tier` must be one of the required checks — that check is what enforces the tier
  obligations. With no required checks GitHub has nothing to wait for and merges at once.
- Never require a check whose workflow is path-filtered (`render-readme`): on a pull request
  that does not match the filter it never reports, and the pull request waits for ever.
- The caller stub must trigger on the `labeled` and `unlabeled` pull_request types as well,
  or applying the label starts no run and nothing happens.

## Solo-maintainer note

With no second human, the T1/T2 "deliberate read" is the only human layer there is. Protect it:
it is worth more than another agent pass. Read the diff cold, not immediately after writing it —
a different day, or at minimum after the agents have reported, so you're reading code rather
than remembering intentions.

The `automerge` flag does not spend that layer, it records it: flagging *is* the act of having
read the diff, and nothing above T0 merges without it. What it buys back is the second trip —
you are not kept waiting on an 18-minute ecosystem check to press a button you have already
decided to press. If you ever find yourself flagging a pull request you have not read, the
flag has become a formality and the layer is gone; that is the thing to watch for, not the
automation itself.

## Overriding

Add the `risk-override` label to skip the gate. It is for a genuine emergency — a broken CI
gate blocking every other PR, say — and the reason belongs in the PR description, because the
label is the only record that the gate was bypassed.

## Why this is computed, not declared

The tier comes from the diff. The box you tick in the PR description is only cross-checked
against it: tick lower than the computed tier and the bot warns, but the computed tier governs.
Author confidence is the least reliable available signal about risk, and it is lowest exactly
when it matters — on the change you were sure was trivial.
