# Stack-Pack: Rust

Gilt, wenn `docs/stack.md` unter „Stack-Packs" `rust` nennt.

## Umgebung
- Rust ist nicht im Factory-Image. Das Repo braucht eine `.factory/Dockerfile`:
  ```dockerfile
  FROM software-factory-job:latest
  USER pwuser
  RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal -c clippy,rustfmt
  ENV PATH=/home/pwuser/.cargo/bin:$PATH
  ```
- Liegt `rust-toolchain.toml` im Repo, gilt diese Version.
- Builds brauchen viel Speicher. Bei knappem Container-Limit `CARGO_BUILD_JOBS` begrenzen (z. B. in den Befehlen `CARGO_BUILD_JOBS=4 cargo …`).

## Code
- `cargo fmt` und `cargo clippy` ohne Warnungen. Kein `#[allow(...)]`, um Clippy zu umgehen, außer mit Begründung im Code.
- Kein `unwrap()`/`expect()` in Bibliothekscode für Fehler, die zur Laufzeit auftreten können; Fehler mit `Result` weitergeben (im Projekt vorhandene Fehler-Crates wie `thiserror`/`anyhow` nutzen).
- Kein `unsafe` ohne zwingenden Grund und `// SAFETY:`-Kommentar.
- Neue Crates nur, wenn die Spec sie braucht, mit Begründung in `design.md`. `Cargo.lock` committen (bei Binaries).

## Tests
- Unit-Tests im Modul (`#[cfg(test)] mod tests`), Integrationstests unter `tests/`.
- Jedes Akzeptanzkriterium bekommt mindestens einen Test. Keine echten externen Dienste oder Geräte in Tests.
- Ohne Web-Oberfläche: in `.factory/setup.json` `"preview": false` setzen.

## Befehle (Standard, siehe `.factory/setup.json`)
- install `cargo fetch`
- checks: `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test`
