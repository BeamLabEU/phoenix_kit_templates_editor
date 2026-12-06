# main since v0.3.0 — follow-up

Claude review (see `CLAUDE_REVIEW.md`): the setup notice no longer claims
nothing is editable on a host that configures layouts only —
`Web.Section.setup_notes/1` also requires `layout_groups: []` and
`shared_layout_editable: false`, matching what `Names.check/2` lets in without
a name prefix. Locked by a section test for each of `layout_groups`,
`layout_group` and `shared_layout_editable`.

HexDocs source links: `docs/0` sets `source_ref: "v#{@version}"`, matching the
`v`-prefixed tags (was the bare version, a ref that does not exist).

Core floor 3.11.0 and Leaf `~> 0.14.0` (see the review's last section):
`Web.CSP` deleted, core's `PhoenixKitWeb.CSP` called directly; a frame letter
no longer forced into Markdown mode or warned about, Leaf 0.14 keeping its
empty lines; old-core fallbacks removed.
