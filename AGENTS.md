# AGENTS.md

Guidance for AI agents working on `phoenix_kit_templates_editor`.

## Overview

A PhoenixKit module that edits the host's email template files — the `phoenix_kit_templates` overrides core renders its emails from — on its own page, Settings › Email templates (`/admin/settings/email-templates`). The host keeps its templates (one directory of files) and a `config :phoenix_kit_templates_editor` block; the tool lives here, so another project gets the same page by adding the dependency and the config. The page is `Web.SettingsLive`; it hosts `Web.Section` (a `Phoenix.LiveComponent`: the config check, the read-only notice, the uncommitted-files list) and the editor. No introduction, hints or README notes on the page; the one piece of setup text is the notice `Web.Section` shows while the config names nothing to edit (`name_prefixes`, `overridable` and `layout_groups` empty, `shared_layout_editable` off — a host with no config yet): it lists `name_prefixes` and `overridable`, and `editable` while that is off, and goes once any of the four is set.

- **Depends on:** `phoenix_kit` `>= 3.15.0 and < 4.0.0` (Hex; floor 3.15.0 — the core this module is built and tested against; it requires Leaf 0.18.3, and its `Mailer.describe_delivery_error/1` masks credentials — ceiling open through every core 3.x), `phoenix_kit_templates` `~> 0.2.5` (hard: the file API, first in 0.2.3; `Substitution.split/1`, 0.2.5 — the placeholders are never parsed by a copy of the library's regex), `phoenix_live_view` `~> 1.1`, `gettext` `~> 1.0`, `leaf` `>= 0.18.3 and < 1.0.0` (the body's editor, core's own requirement, open through later 0.x minors. Its labels come from Leaf's own catalogue; `Web.Letter` passes the page's `locale`. Keep the slash menu and table controls enabled and check Markdown round trips on updates. `Body` relies on Leaf preserving empty lines. Its JavaScript is loaded by core's lazy `Leaf` hook in `window.PhoenixKitHooks`). No sibling `phoenix_kit_*` module deps.
- **Consumed by:** host apps only.
- **Admin surface:** one Settings tab (`settings_tabs/0`, id `:admin_settings_templates_editor`, path `email-templates`, `live_view: {Web.SettingsLive, :index}`; core generates the route) and a card on Admin › Modules. `email_settings_sections/0` is `[]`: core's email settings page has no link-only entry, only embedded sections.
- **Display name** "Template Editor" (`module_name/0` and the permission label; singular, Title Case like the sibling modules). The page it adds is "Email templates".
- **Module key** `"templates_editor"`; settings prefix `templates_editor_` (one key: `templates_editor_enabled`, default off). Sub-permission `templates_editor.write`.

## What this module does NOT do

- **Owns no templates.** The files, their notes (`README.<locale>.md` beside them) and the host's own rules stay in the host; nothing project-specific (a header, a footer, a sending rule) belongs in this package.
- **Is not part of `phoenix_kit_templates`.** That library is a leaf core depends on; a `PhoenixKit.Module` there would make `phoenix_kit ⇄ phoenix_kit_templates` a dependency cycle. The library keeps the renderer and the file API; the UI lives here.
- **Does not widen access.** A route carries one `permission:` key (the module's), so `Web.SettingsLive` asks the whole rule itself — `accessible?/1`: module on, `settings` and `templates_editor` — at mount and on every render; a role without `settings` never reaches the page. The editor re-checks `authorize/2` on every write event.
- **Never reads `editable` from the database or a request.** Whether files may be written is the host's config, exactly `true`; production stays read-only by leaving it unset.
- **Owns no tables and no migrations** — settings only.

## Commands

```bash
mix deps.get
mix test.setup               # once; creates phoenix_kit_templates_editor_test (DB-backed tests are tagged :integration and auto-skip without it)
mix test
mix precommit                # compile --warnings-as-errors + deps.unlock --check-unused + hex.audit + format check + credo --strict + dialyzer
```

`phoenix_kit*` deps resolve from Hex. To run against a local checkout, export
`<APP>_PATH` (the dep's app name upper-cased plus `_PATH`: `PHOENIX_KIT_PATH`,
`PHOENIX_KIT_TEMPLATES_PATH`); `pk_dep/3` in `mix.exs` swaps the Hex pin for a
`path:` dep at resolve time. Unset means the Hex pin, so `mix hex.publish` is
unaffected. Run `mix deps.get` with the var exported before the first
`mix test`, and never commit a hand-edited `path:` tuple.

```bash
PHOENIX_KIT_PATH=../phoenix_kit mix deps.get && PHOENIX_KIT_PATH=../phoenix_kit mix test
```

`mix test.setup` (`ecto.create`) and `mix test.reset` (`ecto.drop` + create) run in `:test` by themselves (`cli/0` `preferred_envs`).

Repo-local aliases:

- `mix quality` — `format` + `credo --strict` + `dialyzer` (applies formatting).
- `mix quality.ci` — `format --check-formatted` + `credo --strict` + `dialyzer`: it CHECKS formatting rather than applying it, so run `mix format` first.

## Conventions

- **Module key** `"templates_editor"` is identical in `module_key/0`, `permission_metadata/0`'s `:key`, the tab's `:permission` and the settings prefix.
- **Access is two keys plus the switch.** `accessible?/1` = module enabled and the scope holds `settings` and `templates_editor`; `authorize(scope, :write)` adds `Scope.can?(scope, "templates_editor.write")`. Every event that changes a file calls `authorize/2` again — never trust what was checked at mount.
- **The page passes the scope in.** `Web.SettingsLive` renders `Web.Section` with `phoenix_kit_current_scope={@phoenix_kit_current_scope}` (the socket's scope, read on every render, so a scope core refreshes mid-session reaches the editor at once); the editor's `authorize` reads it at each event. The host's data comes from `PhoenixKitTemplatesEditor.Config` (and `{module, function}` callbacks in it). A section mounted without a scope is read only. `Web.ScopeHook` is no longer used by the page; the module stays because host configs name it.
- **Which names are touched is `Names.check/2`, never a bare `String.starts_with?`.** The shared `_header`/`_footer`/`_layout` only with `shared_layout_editable: true`; a layout part by its group's exact namespace (`layout_groups`, or a prefix shaped like a part — `_header-shop` covers `shop`/`shop-…`, not `shopx`); the emails core and other modules send (`Names.reserved_names/0`) and a module's own layout group only where `overridable` allows (default `[]`, none; `:all` = all but `Names.auth_emails/0`), and never by the plain "New template" form — only by the Module emails buttons (`Overriding`).
- **Every change on disk is journalled.** A new write path in the editor calls `journal/2` with an event `PhoenixKitTemplatesEditor.Journal` lists; the section logs it to `PhoenixKit.Activity` with the scope of the moment.
- **A mailer's error is shown and logged through `Mailer.describe_delivery_error/1`** (`TestSend`), never with `inspect/1`: an adapter's answer can quote the address and the credentials.
- **A save is checked before it writes** (`Web.Editor.save/3`): the part's file still as fingerprinted at open (else a conflict, nothing written), the subject (one line, at most 998 bytes), raw braces (`{{{x}}}` only for the HTML variables), variables of the other kind (`Variables.check/3`, confirmed by "Save anyway").
- **Every template file is read through `Files.safe_read/2`**, and before a library call reads a template's files (`Overrides.locate/4` follows links and caches what it read; the host's preview and test send read that way) the template directory goes through `Files.check_template/2` — through `Preview.check_templates/2` for an email and its chrome: no symlinks, nothing whose real path leaves the root, nothing over `Overrides.max_bytes/0`. A write first checks the template directory is no link (`Files.check_template_dir/2`). Messages name files relative to the root (`Files.relative/2`).
- **A letter's body is one Leaf editor, the Markdown file is the body.** A save of a dirty body writes `markdown` and the `text` derived from it (the host's `to_text`, else `Converters.to_text/2`); a letter has no text/Markdown/HTML fields or conversion buttons, its HTML file (if any) keeps a code field. Leaf's messages (`{:leaf_changed, …}` through `notify:`) only tell the editor what Leaf holds — they never write; only the Save event does, after every check. Every template/language switch mounts a Leaf of a new id (`Letter.open/2`), a message of another id is dropped, and a switch with an unsaved body asks first (`confirm_switch`), so one language's text is never saved into another. While a focused Leaf is asked to flush, a later event replaces the waiting one, but a waiting Save runs first (`pending_body_action`). Leaf's Markdown goes through `Body.from_editor/1` and back through `Body.to_editor/1`: `Body` holds the placeholder repair and the line-break rule (Leaf writes `<br>` as a bare newline, core's renderer wants an explicit break; never inside a fenced block or a table, whose rows need not start with `|`). Leaf's `deny` is `Letter.denied/0`: the hybrid and HTML modes, and the video (a `<video>` tag, which the renderer drops) — an offer in the slash menu that no letter can carry is denied there, the rest is left to the preview.
- **The first save of a letter's body changes which core path builds its HTML** (text file → Markdown file; see README «What the first save changes»). Core's substitution of multi-line variable values is not ours to change. `Body.from_editor/2` takes the host's `block_placeholders`: no `\\` break after a line that ends with such a placeholder or before one that starts with it, and the text is derived from `from_editor/1` (every break marked), so the text keeps the line. Everything in `Body` is linear in the line's length (no two quantifiers over the same blanks) and the size is checked (`Overrides.max_bytes/0`) before it runs. A switch, a reload or a create with an unsaved body, label or subject asks first (`confirm_switch`); «Discard» draws the open document from its files again unless the event that follows opened another.
- **`Body` compiles its regular expressions once** (`@on_load`, into `:persistent_term`; read with `rx/1`), never as a `~r` in a module attribute or a function: on Erlang/OTP 28 that is compiled again at every use, which made a 256 KiB body take seconds. The hot per-line classes (`is?/2`, `blank?/1`, the quote mark) look at the first character before asking a regex. A line that ends with a bare web address gets a two-space break, not `\\`: the renderer's autolink takes the backslash into the address.
- **Work the page waits on runs bounded** (`Bounded.run/2`, 5 s): converters, the default and the host's preview, `git status`.
- **git runs nothing the repository configures** (`Files.uncommitted/1`): `core.fsmonitor=false`, every filter driver's commands set empty by `-c`, submodules ignored, no lazy fetch, a clean `GIT_*` environment, `timeout -s KILL`. Asking it is a writer's action, once in 5 s.
- **Modes and owners are never changed after a write** (no `chmod`/`chown` anywhere, `Files` moduledoc): the server's umask and the root's setgid bit give `0664`/`2775` (README, installation).
- **The cache is dropped once per change by this module** (the section's `after_change` → `Files.reload/1`, under core's own paths to the root too); the library drops it for the root on every write itself. No `after_write` in the section.
- **The root's limits** (`max_templates`, `max_root_bytes` in `Config`) are checked before a new template, a copy, an override or a save.
- **`Config.load/1` never raises.** A bad config is `{:error, messages}`, shown as an alert on the page; messages name the config key and never an absolute path.
- **`enabled?/0` must never raise.** It `rescue`s and catches `:exit`, returning `false` from every branch.
- **Never hardcode a path.** Links go through `tab_path/1` (the Email templates page), which wraps `PhoenixKit.Utils.Routes.path/2` (URL prefix, admin segment, locale).
- **Gettext** is the module's own backend, `PhoenixKitTemplatesEditor.Gettext` (`priv/gettext`: en, et, ru, uk). Components `use PhoenixKitWeb, :live_component` and then `use Gettext, backend: PhoenixKitTemplatesEditor.Gettext`, which rebinds the macros. Labels core translates itself (`permission_metadata/0`) are raw msgids marked with `gettext_noop/1` so `mix gettext.extract` sees them. The module never sets the locale; core does for its LiveViews.
- **Locales are base codes** (`et`, not `et-EE`). PhoenixKit's languages are dialects; `Config` reduces them with `DialectMapper.extract_base/1`, and the template lookup falls back from a dialect to its base anyway.
- **`css_sources/0` returns `[:phoenix_kit_templates_editor]`** — the host's Tailwind finds the module's classes through core's `:phoenix_kit_css_sources` compiler, no hand-written `@source`.
- **Keep the core pin in the compound form** (`>= 3.15.0 and < 4.0.0`). `test/core_pin_conformance_test.exs` fails the build on a narrowed pin and on a committed `path:` dep.

### Landmines

- **`Scope.can?(scope, "templates_editor.write")` is false while the module is not in `PhoenixKit.ModuleRegistry`** — the sub-permission and the module switch resolve through it — so a write check fails as "forbidden" with every key held. `test_helper.exs` starts the registry; a host needs the module discovered (it is, by `use PhoenixKit.Module` and `:phoenix_kit` in `applications`).
- **A settings read in a unit test answers the default, not the database** (no sandbox checkout in that process). A test about the switch or access with the module on belongs under `:integration`.

## Content-Security-Policy

A host may allow inline code by nonce only (`script-src 'self' 'nonce-…'`, and
the same for `style-src`). Under such a policy:

- **The module writes no inline `<script>`, `<style>` or event handler.** Its
  JavaScript is the `js_sources/0` bundle.
- **Leaf renders an inline `<script>` and `<style>` of its own**, so every Leaf
  render passes `script_nonce={PhoenixKitWeb.CSP.nonce(:script) || ""}` (a
  string to Leaf, `""` for none) and `style_nonce={PhoenixKitWeb.CSP.nonce(:style)}`.
  The one render is `<.live_component module={Leaf}>` in `Web.Letter`.
- **The e-mail preview's `srcdoc` goes through `PhoenixKitWeb.CSP.stamp_styles/1`**:
  the frame inherits the page's policy. Core stamps `<style>` tags only, not
  `style` attributes, and returns the HTML as it is without a page nonce. The
  nonce is never in an e-mail body, a file or an assign.
- **Core's `PhoenixKitWeb.CSP` is called directly** (the floor, 3.15, has
  `nonce/1` and `stamp_styles/2`); no feature detection.
- **The nonces reach the editor through the connected process**: core's admin
  live session (and `use PhoenixKitWeb, :live_view`) restores them. A letter is
  never opened in the first (dead) render, so its Leaf always arrives as a
  patch. No view here is embedded with `live_render/3`.
- **A host that embeds `Web.Editor` or `Web.Section`** in a LiveView outside
  core's live sessions needs `session: {PhoenixKitWeb.CSP, :live_session, []}`
  and `on_mount PhoenixKitWeb.CSP`, or the nonces are `nil` once connected.

Guarded by `test/csp_inline_tags_test.exs` (sources: inline tags, handlers, the
bundle, both attributes on every Leaf render, every `srcdoc` stamped) and
`test/phoenix_kit_templates_editor/web/editor_csp_test.exs` (a rendered letter
editor with and without nonces, the page's `on_mount`, the preview's `srcdoc`).

## Architecture

```
lib/
├── phoenix_kit_templates_editor.ex         # PhoenixKit.Module: callbacks, settings_tabs/0, tab_path/1, accessible?/1, authorize/2
└── phoenix_kit_templates_editor/
    ├── body.ex                              # a letter's body: Leaf's Markdown ⇄ the file's (placeholders, line breaks), text → Markdown
    ├── bounded.ex                           # run work in a task with a deadline (internal)
    ├── catalog.ex                           # the host's emails: list order, entries for core's email preview
    ├── config.ex                            # Config.load/1 — config :phoenix_kit_templates_editor, checked
    ├── converters.ex                        # the editor's buttons: to_text/3, markdown_to_html/2
    ├── files.ex                             # reload, uncommitted (git), safe_read, check_template, usage, realpath
    ├── gettext.ex                           # Gettext backend (priv/gettext)
    ├── html_text.ex                         # HTML → plain text (public)
    ├── journal.ex                           # changes in PhoenixKit's activity log, with a short diff
    ├── languages.ex                         # the language switcher's entries: PhoenixKit's names and flags by base code, Default last
    ├── layouts.ex                           # a root's layouts: parts own/inherited, emails using each, copy/delete
    ├── names.ex                             # which names an editor may touch (shared parts, namespaces, reserved emails, overridable)
    ├── overriding.ex                        # files for a module's email: from its built-in text, the Emails DB row, a layout default
    ├── preview.ex                           # the default preview (no host preview)
    ├── sources.ex                           # where each part of an email core sends comes from (Content.resolve_with_sources)
    ├── test_send.ex                         # "Send to me": the user's own address, throttled, logged
    ├── throttle.ex                          # child: once-per-interval ETS table
    ├── variables.ex                         # a part's variables by template kind; the save check
    ├── watcher.ex                           # child: re-reads the files every 2 s where edited/watched
    └── web/
        ├── editor/                          # layouts, module emails, variables and preview components; save, conflict and layout actions
        ├── letter.ex                        # Web.Letter — a letter's body: one Leaf per document, what its messages may do, the field
        ├── editor.ex                        # Web.Editor — the editor LiveComponent (from phoenix_kit_templates 0.2.4)
        ├── scope_hook.ex                    # on_mount hook; kept for host configs, the page does not use it
        ├── section.ex                       # the page's LiveComponent: config check, notices, mounts the editor
        └── settings_live.ex                 # the Settings page (route generated by core): access check, hosts the section
priv/static/assets/phoenix_kit_templates_editor.js  # the variables hook (js_sources/0), no build step
```

| Callback | Value |
|---|---|
| `enabled?/0` | `templates_editor_enabled`, default `false` |
| `permission_metadata/0` | key `templates_editor`, icon `hero-document-text`, sub-permission `write`, `gettext_backend` |
| `settings_tabs/0` | one `Tab`: `:admin_settings_templates_editor`, `parent: :admin_settings`, path `email-templates`, `permission: "templates_editor"`, `live_view: {Web.SettingsLive, :index}`, `gettext_backend` |
| `email_settings_sections/0` | `[]` |
| `email_templates/0` | `Catalog.entries/1` with `catalog: true`, else `[]` |
| `children/0` | `[Watcher, Throttle]` (the Watcher decides in `init/1`) |
| `css_sources/0` | `[:phoenix_kit_templates_editor]` |
| `js_sources/0` | `priv/static/assets/phoenix_kit_templates_editor.js`, global `PhoenixKitTemplatesEditorHooks`, `scope: :admin` with `hooks:` naming every exported hook |
| `migration_module/0` | not set |

Config keys and defaults: `PhoenixKitTemplatesEditor.Config` `@moduledoc` (the table there is the reference).

## Database & migrations

None — settings only. `migration_module/0` is not set; the one setting row (`templates_editor_enabled`) is written by core's `Settings.update_boolean_setting_with_module/3`.

## Testing

- Test DB `phoenix_kit_templates_editor_test` (suffix `MIX_TEST_PARTITION`; `PGDATABASE` overrides the name). Env honoured: `PGUSER` (default `postgres`), `PGPASSWORD` (default `postgres`), `PGHOST` (default `localhost`), `PGDATABASE`, `PGPOOL` (pool size; on a shared Postgres use a small one and `--max-cases`).
- Without Postgres: behaviour, `Config`, section render, i18n and conformance tests run; `test/integration/` is tagged `:integration` through `DataCase` and excluded automatically.
- `test_helper.exs` probes the database with core's `PhoenixKit.TestSupport.PostgresPreflight`, starts `Test.Repo`, builds the schema with `PhoenixKit.Migration.ensure_current/2`, starts `PhoenixKit.PubSub.Manager` and `PhoenixKit.ModuleRegistry`, and sets core's URL-prefix cache to `"/"`.
- The settings cache (`PhoenixKit.Cache`) is deliberately not started: a cached value would outlive each test's sandbox rollback. Core logs a warning about it on every settings read, so `config/test.exs` sets the logger to `:error`.
- Editor tests (`test/phoenix_kit_templates_editor/web/editor*_test.exs`) use `PhoenixKitTemplatesEditor.EditorCase`: a `tmp_dir` root, the editor mounted in `Test.EditorHost` (a LiveView) on `Test.Endpoint` through `live_isolated/3`. A session cannot carry a function, so `mount_editor/2` hands function-valued options to the host right after the mount. The page language is `opts[:locale]`, put on the module's Gettext backend in the host's `mount`.
- `Config` tests that pass `root: nil` change `config :phoenix_kit, :template_paths` and restore it; that file and the section test are not `async`.
- Section tests use `PhoenixKitTemplatesEditor.SectionCase`: `configure/1` sets the module's config keys for one test, `mount_section/1` mounts `Test.SectionHost` (the page in miniature: it puts a session scope on the socket and mounts the section with the scope as an assign; `{:scope, scope}` swaps it); `Test.SettingsPage` runs the real `Web.SettingsLive` the same way. Writing needs the module enabled, so those tests are `:integration`.
- `test_helper.exs` also starts `Throttle` (a module child in a host).
- `Test.FakeProvider` (core's `:email_provider` seam: the Emails module's database templates from the app env) and `Test.FakeTemplateExport` (set as `:template_export`, an internal seam of `Overriding`) stand in for `phoenix_kit_emails`, which is not a dependency; tests using them change the application env and are not `async`.
- The test logger level is `:error`; a test about a warning sets `Logger.put_module_level(Module, :warning)` and deletes it on exit.

```bash
mix test                                   # all tests (:integration excluded without a DB)
mix test test/phoenix_kit_templates_editor # Config and section only
mix test --only integration
```

## Feature notes

None yet. Behaviour is documented in `@moduledoc`s (`PhoenixKitTemplatesEditor`, `Config`, `Web.Section`) and the README.

## Versioning & releases

SemVer. The version is single-sourced in `mix.exs` (`@version`); `version/0`
reads it at compile time and the behaviour test asserts against
`Mix.Project.config()[:version]`, so nothing else needs bumping.

Release procedure (the steps the maintainer runs):

1. Bump `@version` in `mix.exs`; add a `CHANGELOG.md` entry headed `## x.y.z - YYYY-MM-DD`.
2. `mix precommit` clean.
3. Commit (`"Bump version to x.y.z"`) and push; verify the push landed.
4. `mix hex.publish`.
5. Tag, matching the form of the newest existing tag (`git tag --sort=-creatordate | head -1` shows it), and push the tag.
6. GitHub release via `gh release create` if the repo does those (`gh release list` shows whether it does).

Tags are immutable pointers: never tag before the commit is pushed and the
publish has succeeded.

## Pull requests & commits

- Commit messages start with an action verb (`Add`, `Update`, `Fix`, `Remove`, `Merge`).
- Version bumps and CHANGELOG entries land with the release commit on upstream, not in feature PRs.
- **Review files** (same rule as `phoenix_kit` core). Where a review goes depends on what was reviewed:

  | What was reviewed | Where the review goes |
  |---|---|
  | One pull request | `dev_docs/pull_requests/{year}/{pr_number}-{slug}/{AGENT}_REVIEW.md` |
  | A release (everything since the last release, before the next) | `dev_docs/release_reviews/{version}/{AGENT}_REVIEW.md` |
  | Anything else (direct commits, a batch of merges, a topic, a week) | `dev_docs/reviews/{YYYY-MM-DD}-{topic}/{AGENT}_REVIEW.md` |

- ⚠️ **`dev_docs/pull_requests/` holds pull requests only.** Every folder in it starts with a real PR number. A review of anything that is not one PR goes to `release_reviews/` or `reviews/`. A review of several PRs at once writes one file per PR there and its summary in `reviews/`.
- **Only `pull_requests/` has a `{year}/` level.** `release_reviews/` is by version (`1.2.0`, no `v`), `reviews/` by the day of the review and a topic (`2026-11-05-direct-commits`).
- **A release review is filed under the version it is for**, not under a date. The folder is made when the first review is written, and is used by every agent reviewing that release.
- **Each agent writes its own file** (`CLAUDE_REVIEW.md`, `CODEX_REVIEW.md`, `GEMINI_REVIEW.md`, …) and never edits another agent's. A second review of the same thing by the same agent is a new section in its own file, or a file with the date in its name (`CODEX_REVIEW_2026-11-21.md`). `FOLLOW_UP.md` beside the reviews records how each finding was resolved.
- **A review is written to its file, not only said in the chat.** A review that fixed things names the commits.
- **Severities:** `BUG - CRITICAL/HIGH/MEDIUM`, `IMPROVEMENT - HIGH/MEDIUM`, `NITPICK`.

## TODOs

- **Variable descriptions come from the host** (`describe_variables`); core's catalogue has no description field. Trigger: a core PR adding one.
- **The library's cache is reset key by key** (`Overrides.reset_cache/1` walks `:persistent_term`, and every erase costs the VM a global collection); resetting by a generation counter is a library change. Trigger: a `phoenix_kit_templates` release with generation-based cache reset. Until then Reload is a writer's, once in 5 s.
- **The library's lookup follows links** (`Overrides.locate/4`, `copy_template/3`): the module checks the template directories before calling it (`Files.check_template/2`), which leaves a race between the check and the read. A library change making `locate` and `copy_template` refuse links closes it. Trigger: a `phoenix_kit_templates` release whose lookup and copy refuse links.
- **No transfer of an Emails database row over existing files**: "Create file from the database template" is offered only while the email has no file. Doing it over files needs a diff and a confirmation. Trigger: a host that keeps database rows and files of the same email.
