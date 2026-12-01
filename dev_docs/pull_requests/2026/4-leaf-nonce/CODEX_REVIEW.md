# PR #4 · Leaf CSP nonces

The connected editor passes the page's script and style nonces to Leaf. The rendered LiveView test checks both tags again after a language switch mounts a new editor. The preview retains its iframe sandbox and CSP. PhoenixKit 3.10.0 lacks the optional preview style-stamping function, so preview styles under a nonce-only policy still depend on a newer core.

**IMPROVEMENT - MEDIUM** The Leaf source check could match a nonce lookup in a neighboring attribute on the same line. That could hide a regression in a second Leaf render outside the rendered test's coverage.

**IMPROVEMENT - MEDIUM** The inline-tag check accepted either kind of nonce anywhere on a tag and treated a data-src attribute as an external script. A tag could pass this check and still be blocked by the browser.
