# envsubst-rs

A small Rust implementation of `envsubst`: it reads a template, replaces environment variable references with values from the current process environment, and writes the rendered result. It can be used either as a command-line tool or as a Rust library via `envsubst::Parser`.

## What it is useful for

- Rendering configuration files from environment variables in scripts or containers.
- Filling simple deployment templates without pulling in a full templating engine.
- Using a lightweight Rust parser for env-var substitution from any `BufRead` input to any `Write` output.

## Supported syntax

By default variables start with `$`:

- `$VAR`
- `${VAR}`

A custom single-character delimiter can be selected with `--delimiter` / `-d`, for example `@VAR` or `@{VAR}`.

Variable names are parsed as alphabetic Unicode characters plus underscores (`_`). Digits are not part of variable names in the current parser.

## Behavior

- Input comes from `--input` / `-i`; if omitted, stdin is used.
- Output goes to `--output` / `-o`; if omitted, stdout is used.
- Missing variables render as an empty string by default.
- With `--fail` / `-f`, the command returns an error when a referenced variable is not set.
- Braced variables must be closed. For example, `${NAME` is an error.
- Shell-style expansions such as `${NAME:-default}` are not supported.
- No escaping mechanism is currently implemented for literal delimiters.

## Differences from GNU `envsubst`

`envsubst-rs` intentionally follows the common `$VAR` / `${VAR}` replacement model, but it is not a drop-in clone of GNU `envsubst` from `gettext`.

| Area | GNU `envsubst` | `envsubst-rs` |
| --- | --- | --- |
| Input/output files | Reads stdin and writes stdout; shell redirection is used for files. | Adds `--input` / `-i` and `--output` / `-o` flags while still falling back to stdin/stdout. |
| Missing variables | Replaces unset variables with an empty string. | Replaces unset variables with an empty string by default, or fails with `--fail` / `-f`. |
| Variable filtering | Optional `SHELL-FORMAT` limits which variables are substituted. | No `SHELL-FORMAT` filter; every parsed variable is substituted. |
| Listing variables | `--variables` prints variables found in `SHELL-FORMAT`. | No variable-listing mode. |
| Custom delimiter | `$` is fixed. | `--delimiter` / `-d` can use another single-character prefix, such as `@VAR` or `@{VAR}`. |
| Variable names | Shell-style names: letters, digits, and underscores, with digits allowed after the first character. | Alphabetic Unicode characters and underscores only; digits are not currently part of variable names. |
| Braced expressions | `${VAR}` is supported; shell parameter expansions such as `${VAR:-default}` are left unchanged. | `${VAR}` is supported; unsupported content inside braces, including `${VAR:-default}`, is treated as a parse error. |
| Library use | Command-line tool only. | Exposes `envsubst::Parser` for Rust code that wants to substitute from any `BufRead` to any `Write`. |

## Build and test

This repository is a Cargo project using Rust 2018.

```sh
cargo build
cargo test
```

To install the command from a local checkout:

```sh
cargo install --path .
```

### Container image

Release tags publish a multi-platform image for Linux on AMD64 and ARM64. The final image runs as a non-root user on Distroless and contains a statically linked, size-optimized binary.

```sh
printf 'Hello $NAME\n' | container run --rm -i \
  -e NAME=Jayson ghcr.io/jaysonsantos/envsubst-rs:latest
```

Build the image locally with Apple's `container` CLI:

```sh
container build \
  --platform linux/amd64 \
  --platform linux/arm64 \
  -t envsubst-rs:local .
```

## CLI usage

Render from stdin to stdout:

```sh
export NAME=Jayson
printf 'Hello $NAME\n' | cargo run --quiet --
# Hello Jayson
```

Render a file to another file:

```sh
export IMAGE_TAG=v1.2.3
cargo run -- --input deployment.yaml.tpl --output deployment.yaml
```

Fail if a variable is missing:

```sh
printf 'required=$MISSING\n' | cargo run -- --fail
# Error: The variable MISSING is not set
```

Use a custom delimiter:

```sh
export SERVICE=api
printf 'service=@SERVICE\n' | cargo run -- --delimiter @
# service=api
```

## Library usage

`Parser::new` accepts any `BufRead` input, any `Write` output, a `fail_when_not_found` flag, and an optional delimiter.

```rust
use std::io::{BufReader, Cursor};
use envsubst::Parser;

let input = BufReader::new(Cursor::new("Hello $NAME"));
let mut output = Cursor::new(Vec::new());
let mut parser = Parser::new(input, &mut output, false, None);
parser.process()?;
```

Pass `Some('@')` or another `char` as the delimiter to use custom variable prefixes.
