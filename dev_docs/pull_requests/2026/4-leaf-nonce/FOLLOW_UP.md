Matched the nonce lookup within its corresponding Leaf attribute and added a regression assertion for a lookup placed in a neighboring attribute. Resolved the lockfile conflict using the existing PhoenixKit 3.10.0 and Leaf 0.13.7 entries on main.

Checked inline script and style tags for their corresponding nonce attribute. Added regression cases for the wrong nonce kind and lookalike data attributes.

Vibe review (see `VIBE_REVIEW.md`): `Web.CSP.stamp_styles/1` no longer calls core's `stamp_styles/2` with a `nil` nonce — without a page style nonce the HTML is returned untouched on every core, so no core's `nil`-handling has to be trusted. The "helper only" guard's regexes are now `@core_call`/`@core_on_mount` attributes with a pattern test that locks both `on_mount` forms (paren-less included) and rejects the wrapper's own `PhoenixKitTemplatesEditor.Web.CSP` name.
