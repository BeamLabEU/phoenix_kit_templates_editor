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
