# PR #4 · Leaf CSP nonces — Claude review

By timujinne, merged 2026-12-01. First reviewed as part of the 0.3.1 range
(`../main-since-0.3.0/CLAUDE_REVIEW.md`), where the PR's `Web.CSP` wrapper was
replaced by core's `PhoenixKitWeb.CSP`. This is a second look on core 3.15.0
and Leaf 0.18.3.

Verified, no issue: the one Leaf render passes both nonces, the preview's
`srcdoc` is stamped, and core's `PhoenixKitWeb.CSP` did not change between
3.14.1 and 3.15.0.

**IMPROVEMENT - MEDIUM** (fixed) The rendered test looked at Leaf's own two
tags only. It now also runs core 3.15's `PhoenixKit.Test.CSP.assert_nonced/2`
over the whole rendered editor, so an inline tag from any other component
fails it.
