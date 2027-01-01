# PR #2 · Settings page and the Leaf body editor — Claude review

By timujinne, merged 2026-11-19. Reviewed as the code stands on `main` today,
after Codex's review and its fixes, against core 3.15.0 and Leaf 0.18.3. Not a
second line-by-line reading of the whole PR: the scope was the page, the
browser hooks, Leaf's messages, the save, conflict and layout actions, the
preview pane and "Send to me".

**BUG - MEDIUM** (fixed) A Save could be dropped. With Leaf focused, an event
waits until Leaf has sent its last keystrokes, and only one event could wait:
a template or language clicked before the answer to a Save arrived took the
Save's place. Nothing was written, and the switch then offered to discard the
body the writer had just saved. A waiting Save now runs first and the later
event after it (`pending_body_action` in `Web.Editor`). Any other waiting
event is still replaced by the later one, and two quick Saves are one. Two
tests; the first fails on the old code.

**BUG - MEDIUM** (fixed) "Send to me" showed and logged a mailer's error with
`inspect/1`. An adapter's answer can quote the recipient's address and the
credentials it was given. `TestSend` now uses
`PhoenixKit.Mailer.describe_delivery_error/1`, the description core's own log
line uses, which also masks credentials in 3.15. A host's `test_send`
callback's own reason is still shown as given. A test with a refusing adapter
fails on the old code.

Checked against core 3.15.0 and Leaf 0.18.3, no change needed:

- Leaf 0.18.3 replaces a document only when `document_key` changes. The
  editor mounts a Leaf of a new id for every document, so it needs no key.
- The HTML mode is opt-in since Leaf 0.15; `Letter.denied/0` still names it,
  which is harmless and keeps the rule explicit.
- Of the core components used here, `status_badge`, `nav_tabs`, `checkbox`
  and the table menu's module changed; their new attributes are optional.
  `PhoenixKit.Activity.log/1` keeps its contract.

**NITPICK** (not changed) `describe_delivery_error/1` is public with a spec
but `@doc false` in core. Core's sentences for an administrator
(`PhoenixKitWeb.Live.Settings.SendErrorMessage`) are private to its settings
page, so the notice shows the masked term, not a sentence.
