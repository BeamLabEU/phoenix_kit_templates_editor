# main since v0.3.0 — Claude review

Everything on `main` after the 0.3.0 release (`v0.3.0..c4f9000`), ahead of
0.3.1: PR #4 (Leaf CSP nonces, `Web.CSP`, the preview's stamped `srcdoc`),
PR #5 (db_connection 2.10.3), and the direct commits — the display name
"Template Editor" (`d97e374`), the setup notice (`c4f9000`) and the lockfile
upgrades (`82aefb8`). PRs #4 and #5 already carry Codex and Vibe reviews; this
one reads the whole range again, not anchored on theirs.

Verified, no issue:

- `Web.CSP` is the only caller of `PhoenixKitWeb.CSP`, feature-detected with
  `Code.ensure_loaded?/1` + `function_exported?/3` and `apply/3`; `nonce/1`
  normalizes `""` to `nil`; `stamp_styles/1` skips core without a nonce. The
  one Leaf render (`Web.Letter`) passes both nonces through the live-component
  form, so Leaf before 0.13.5 ignores `style_nonce` without a compile warning.
- The display-name rename is consistent: `module_name/0`, the permission
  label (`gettext_noop`), the section's two messages, the Hex description, the
  README, and `en`/`et`/`ru` translations of every new or renamed msgid (no
  empty or fuzzy entries).
- The setup notice renders only inside `<%= if @config do %>`, so the config
  error branch (which assigns no `:setup`) never reads it; the notice names no
  absolute path.
- The dependency commits change `mix.lock` only: `mix.exs` pins (core
  `>= 3.5.0 and < 4.0.0`, Leaf `~> 0.11.0 or ~> 0.12.0 or ~> 0.13.0`) are
  untouched, and a lockfile is not part of the Hex package.

**BUG - MEDIUM** (fixed) The setup notice — "The template editor is not set
up yet. Nothing can be edited here until …" — keyed only on `name_prefixes`
and `overridable` being empty. `Names.check/2` lets a layout group's parts in
by `layout_groups` (or `layout_group`) and the shared `_header`/`_footer`/
`_layout` by `shared_layout_editable: true`, neither needing a name prefix. A
host that gives the editor its layouts only had an editable layouts list
under a notice saying nothing could be edited. The notice now also requires
`layout_groups: []` and `shared_layout_editable: false`; a test covers
`layout_groups`, `layout_group` and `shared_layout_editable` each alone (it
fails on the old condition). Section moduledoc, README «The page» and
AGENTS.md updated to the four keys.

**NITPICK** (not changed) On the locked core 3.10.0 the preview's `<style>`
stamping is a no-op (no `stamp_styles/2` yet), as the README and AGENTS.md
say; nothing to do in this module until a core ships it.

**BUG - MEDIUM** (fixed, pre-existing) `docs/0`'s `source_ref: @version`
points HexDocs' source links at `…/tree/0.3.1`, but the repository's tags are
`v`-prefixed (`v0.3.0`), so every "View source" link on HexDocs led to a ref
that does not exist. Now `source_ref: "v#{@version}"`, the form of the tags.

## Core floor raised to 3.11.0 (maintainer's request)

Core 3.11.0 (Hex, 2026-12-06) requires `leaf ~> 0.14`; 0.3.0's
`~> 0.11.0 or ~> 0.12.0 or ~> 0.13.0` makes the two unsolvable together, so a
host upgrading core cannot keep 0.3.0. The floor is now `>= 3.11.0 and
< 4.0.0` and Leaf `~> 0.14.0` (one minor, as before: Leaf changes what it
writes between minors).

Checked against Leaf 0.14.1: every attribute `Web.Letter` passes still
exists, the `:flush` action and the `leaf_focus`/`leaf_flushed`/
`leaf_changed`/`leaf_mode_changed` messages are unchanged, and the suite
passed unmodified on 3.11.0 + 0.14.1 apart from the pin test.

**IMPROVEMENT - MEDIUM** (fixed) Leaf 0.14 keeps empty lines as part of the
document (#18): `"A\n\n\nB"` renders as A, an empty paragraph, B, and is
written back the same. The editor still opened a frame letter (`Body.room?/1`)
in Markdown mode and, in the visual mode, warned that only one blank line of
each run survives — now false. Removed the forced mode and the note (and its
msgid); a letter opens in the mode chosen last. The test asserts the
rendered visual surface (`<p>Tere!</p><p><br/></p><p><br/></p>…`) so a
Leaf that drops empty lines again fails it. README «Room left on purpose»
and the `Body`/`Web.Letter` docs say what the HTML (one paragraph break) and
the text file (the run) get.

**IMPROVEMENT - MEDIUM** (fixed) With core 3.11 having `nonce/1` and
`stamp_styles/2`, `Web.CSP`'s feature detection had nothing left to detect.
Deleted the module, as its moduledoc said to (it was never released);
`Web.Letter` and `PreviewPane` call `PhoenixKitWeb.CSP` directly. The source
guards check `PhoenixKitWeb.CSP.nonce/1` on both Leaf attributes and
`PhoenixKitWeb.CSP.stamp_styles(` on every `srcdoc`; the rendered test has no
skips left (the preview's stamped `<style>` is asserted outright).

**NITPICK** (fixed) Old-core leftovers: the preview tabs' wrapper `<div>`
(`nav_tabs` took no `id` before core 3.6) is gone, the id is on `nav_tabs`;
the version branches in the sign-in emails test, the "older core ignores"
note on `js_sources/0`, the 3.6/3.7 note in `Names` and the conditional
`on_mount` in the test host are gone.
