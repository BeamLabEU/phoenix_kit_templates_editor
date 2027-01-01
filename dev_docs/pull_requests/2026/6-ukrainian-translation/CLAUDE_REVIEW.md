# PR #6 · Add Ukrainian (uk) translation — Claude review

By timujinne. Reviewed at `a37fbb1`, merged into `main` with this review.

Adds `priv/gettext/uk` (195 entries), a catalogue test and `uk` in the i18n
smoke test and the docs; no code path changes.

Verified, no issue:

- Every translation read against its msgid: the placeholders are kept, and
  the button names quoted in sentences are the buttons' own translations
  («Зберегти», «Перечитати»).
- Names of core's own pages and modules match core 3.15.0's Ukrainian
  catalogue: «Попередній перегляд листів», «Листи», «Налаштування».
- Merged on core 3.15.0 and Leaf 0.18.3, the full suite passes (900 tests,
  0 failures). The wall-clock failures the PR reports on a loaded machine did
  not appear.

**IMPROVEMENT - MEDIUM** (fixed) The README said that Leaf's own buttons are
in English. Leaf has shipped its own catalogues, Ukrainian among them, since
0.16. `Web.Letter` now passes the language of this module's catalogue as
Leaf's `locale`, so the body's toolbar cannot differ from the fields around
it. A test opens a letter in `uk` and checks the toolbar's titles.

**NITPICK** (fixed) The line references in `default.pot` and the four
catalogues were outdated; regenerated with `mix gettext.extract --merge`. No
message was added, removed or reworded.
