# PR #5 · db_connection 2.10.3 — Claude review

By timujinne, merged 2026-12-01. A one-line `mix.lock` update for a security
advisory. No findings: the lock on `main` holds `db_connection` 2.10.3, and
`mix hex.audit` is part of `mix precommit`, which passes.
