# Repository Guidelines

## Project Structure & Module Organization

This is a Rust 2018 Cargo project that provides both the `envsubst` CLI and a reusable library. `src/main.rs` handles command-line arguments and file/stdin I/O. `src/lib.rs` exposes the public library API, while `src/parser.rs` contains the substitution state machine and its unit tests. Criterion benchmarks live in `benches/rendering.rs`. User-facing behavior is documented in `README.md`, and release notes belong in `CHANGELOG.md`. GitHub Actions under `.github/workflows/` build, test, lint, and publish tagged releases.

## Build, Test, and Development Commands

- `cargo build` compiles the library and CLI in debug mode.
- `cargo run -- --input template.txt --output rendered.txt` runs the CLI locally. Omit the paths to use stdin and stdout.
- `cargo test` runs all unit tests.
- `cargo fmt -- --check` verifies rustfmt formatting; run `cargo fmt` to apply it.
- `cargo clippy` checks the library and CLI for common Rust mistakes.
- `cargo build --release` creates the optimized binary at `target/release/envsubst`.

## Coding Style & Naming Conventions

Use standard rustfmt output (four-space indentation and trailing commas in multiline constructs). Follow Rust naming conventions: `snake_case` for functions, modules, variables, and tests; `PascalCase` for structs and enums; `SCREAMING_SNAKE_CASE` for constants. Keep parsing behavior in `parser.rs`, CLI concerns in `main.rs`, and public exports in `lib.rs`. Prefer `anyhow::Result` and add useful context to I/O or environment errors.

## Testing Guidelines

Add focused `#[test]` cases to the `tests` module in `src/parser.rs`. Name tests after observable behavior, such as `test_missing` or `test_with_braces`, and cover successful rendering plus error messages. Run `cargo test`, formatting, and Clippy before submitting. Update `benches/rendering.rs` when changing performance-sensitive parsing paths.

## Commit & Pull Request Guidelines

History uses short, imperative subjects with Conventional Commit-style prefixes such as `feat:`, `docs:`, and `chore:`. Keep each commit scoped to one concern. Pull requests should explain the behavior changed, call out compatibility differences from GNU `envsubst`, link relevant issues, and list validation commands. Include before/after CLI examples for user-visible output changes and benchmark results for performance claims.

## Agent Workflow

Before editing, run `git fetch origin --prune` and ensure the working branch includes the remote default branch, currently `origin/master`. Preserve unrelated local changes and keep generated `target/` artifacts out of commits.
