# Contributing to ggseg

Thank you for considering contributing to ggseg! This document outlines how to contribute to any repository in the ggseg organization.

## Getting Started

1. Fork the repository you want to contribute to
2. Clone your fork locally
3. Create a new branch for your contribution

## Types of Contributions

### Bug Reports

- Use the bug report issue template
- Include a minimal reproducible example (reprex)
- Specify your R version and relevant package versions

### Feature Requests

- Use the feature request issue template
- Explain the use case and why existing functionality doesn't cover it

### Atlas Requests

Want a new brain atlas added to ggseg? Please check the [Atlas Wishlist](https://github.com/orgs/ggseg/discussions/categories/atlas-wishlist) first to see if it has already been requested. If not, post your request there. Atlas requests should go to Discussions, not Issues.

### Contributing an Atlas

Want to create and contribute a new atlas yourself? The [ggsegExtra](https://ggseg.github.io/ggsegExtra/) package provides functionality to create ggseg-compatible atlases.

Once your atlas package is ready, there are two ways to make it part of the ecosystem:

1. **Add to the ggseg organization** - Transfer or add your repository to the ggseg GitHub organization
2. **Link via r-universe** - Keep the package on your own GitHub account and have it linked through the ggseg r-universe

Reach out via [Discussions](https://github.com/orgs/ggseg/discussions) to coordinate adding your atlas to the ecosystem.

### Code Contributions

#### Before You Start

- For major changes, open an issue first to discuss your proposal
- Check existing issues and PRs to avoid duplicate work

#### Development Workflow

1. Install development dependencies: `devtools::install_dev_deps()`
2. Make your changes
3. Add or update tests as needed
4. Run `devtools::check()` and ensure it passes
5. Update documentation if you've changed function behavior

#### Code Style

- Follow the [tidyverse style guide](https://style.tidyverse.org/)
- Use roxygen2 for documentation
- Write tests using testthat

#### Versions and NEWS

A dev version bump and a `NEWS.md` entry record a change to **how the
package's functions behave**. They are not a changelog of work done.

Bump the version and add a NEWS bullet when the change alters what the
package does:

- new, renamed, deprecated or removed functions or arguments
- changed defaults, return values, classes or printed output
- changed messages, warnings or errors a user can see
- bug fixes to released behaviour
- changed data shipped with the package
- a raised dependency floor, since it changes what installs

Do **neither** when the change cannot show up in a user's session:

- comments, including lint and coverage directives
- tests, fixtures and snapshots
- CI workflows, `.Rbuildignore`, `Config/` entries
- documentation: rewording, clarifying, fixing an example, a cross-reference
  or a vignette. This holds even when the old text was wrong -- a reader was
  misled, but no function changed, and the correction belongs in the commit
  message where someone looking for it will be
- roxygen regeneration with no text change
- refactors that keep behaviour identical

The version string is r-universe's cache key, so a bump with nothing behind
it republishes for no reason, and a NEWS file padded with invisible work is
harder to read for the changes that matter. When in doubt, ask whether
someone's *code* would behave differently after upgrading; if only their
reading experience changes, leave both alone.

The boundary runs between documentation and output. Rewriting the text that
describes `f()` is documentation. Changing the message `f()` prints is
behaviour, and belongs in NEWS.

#### Pull Requests

- Use a clear, descriptive title
- Reference any related issues
- Describe what your changes do and why
- Ensure all CI checks pass

### Documentation

Documentation improvements are always welcome. This includes:

- Fixing typos
- Clarifying confusing sections
- Adding examples
- Improving vignettes

## Code of Conduct

Please note that ggseg projects are released with a [Contributor Code of Conduct](CODE_OF_CONDUCT.md). By participating in this project you agree to abide by its terms.

## Questions?

If you're unsure about anything, feel free to open an issue to ask.
