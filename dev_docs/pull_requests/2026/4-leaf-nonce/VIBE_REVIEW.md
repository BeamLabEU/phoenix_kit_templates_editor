# PR #4 · Leaf CSP nonces — Vibe review

Reviewed the merged diff (`acb4356...b497064`): `Web.CSP` (new), the two nonce
attributes on the Leaf render in `Web.Letter`, the stamped `srcdoc` in
`PreviewPane`, the docs, and the two guard/rendered tests. Full suite green on
the locked PhoenixKit 3.10.0 / Leaf 0.13.7 (885 tests, 0 failures; the one skip
is the `stamp_styles/2` case, absent from core 3.10.0 by design).

Verified, no issue:

- `Web.CSP` is the only caller of `PhoenixKitWeb.CSP`; the `apply/3`
  feature detection compiles under `--warnings-as-errors` and answers `nil`
  where the function is missing. `nonce/1` normalizes `""` to `nil`.
- `Web.Letter` is the only Leaf render in `lib/` and uses the
  `<.live_component module={Leaf}>` form with both nonces; the source test
  enforces it and the rendered test sees `style-n0nce`/`script-n0nce` on Leaf's
  own inline tags in the connected process, and again after a language switch
  mounts a new Leaf id.
- The preview's `srcdoc` goes through `Web.CSP.stamp_styles/1` after
  `with_policy/2`; the frame keeps `sandbox=""` and its own meta policy, which
  intersects with the inherited one (a nonce in the inherited `style-src`
  ignores the meta's `'unsafe-inline'`, so stamping is what lets the e-mail's
  `<style>` through).
- The page gets its nonces from `use PhoenixKitWeb, :live_view`'s `on_mount`
  (asserted against `SettingsLive.__live__().lifecycle.mount`).

**IMPROVEMENT - MEDIUM** (fixed) `stamp_styles/1` passed a `nil` nonce into
core's `stamp_styles/2`, trusting each core's `nil`-handling to leave the HTML
alone. It now skips the core call without a style nonce, so "no page nonce"
means byte-identical HTML on every core, present and future.

**NITPICK** (fixed) The "called through the feature-detecting helper only"
guard matched its regexes inline, untested. They are now `@core_call` /
`@core_on_mount` module attributes with a pattern test locking both `on_mount`
forms (with and without parentheses) and the negative case: the wrapper's own
`PhoenixKitTemplatesEditor.Web.CSP.nonce(...)` must not match.

**NITPICK** (not a bug) On the locked core 3.10.0 the preview's `<style>`
stamping is skipped (no `stamp_styles/2` before a later core) — exactly what
README and AGENTS.md document; the test reports itself as skipped there.
