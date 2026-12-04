# explore-laravel-rust

A ready-made environment for trying [Laravel for Rust](https://laravel.com/blog/introducing-laravel-for-rust):
Laravel's conventions (routing, migrations, queues, broadcasting, testing) as a full-stack
Rust framework on Axum and Tokio, in beta.

This repository holds no application yet. It holds the devcontainer, a database beside it,
and this guide. Making the app with `laravel new` is the first thing you do together.

## What's in the box

| | |
|---|---|
| Base | Ubuntu 24.04 |
| Rust | latest stable through rustup (the framework asks for 1.99 or later), with rustfmt, clippy and rust-analyzer |
| Node | current LTS, for the Vite front end |
| Laravel CLI | installed by `laravel.com/install.sh` into `~/.laravel/bin`, linked as `laravel` |
| PostgreSQL 17 | host `db`, user `laravel`, password `laravel`, database `laravel` |
| Valkey 8 | host `valkey`, port 6379, for when you get to caches and queues |
| Tools | `psql`, pkg-config, OpenSSL and libpq headers |
| VM size (desolate) | 4 CPUs, 8 GiB memory, 30 GiB disk, lowered to what your Mac has |

## Get going

```bash
desolate clone <owner>/explore-laravel-rust   # once per Mac; add --anonymous or --no-push if you are not an admin of the repo
desolate up <owner>--explore-laravel-rust --name friday --branch friday/<your-names>
desolate editor <owner>--explore-laravel-rust/friday --open
```

The first `up` pulls the images, installs Rust and Node, then the Laravel CLI. The end of
the setup log lists the versions it found. Then, in the editor's terminal:

```bash
scripts/new-app.sh example-app     # runs `laravel new example-app --rust`, then fixes its .env (below)
cd example-app
laravel migrate
laravel dev                        # the app, a queue worker and Vite
```

The first `laravel dev` compiles the whole dependency tree: a good moment to read
`src/routes/web.rs` together. When it is up, `desolate ports` on your Mac prints the
address for port 8000 (`http://<workspace-name>.localhost:8000`). The
`http://127.0.0.1:8000` the docs mention is inside the workspace, not on your Mac.

### The one thing that differs from the docs: the database host

The [installation guide](https://laravel.com/rust/docs/installation) assumes Postgres on
`127.0.0.1`. Here it is a container beside yours, at the host name `db`. A new app's `.env`
needs:

```ini
DB_CONNECTION=postgres
DATABASE_URL=postgres://laravel:laravel@db/laravel
```

`scripts/new-app.sh` makes that edit for you (and keeps the original as `.env.orig`). If
you run `laravel new` directly, make it by hand. To look inside the database:

```bash
psql postgres://laravel:laravel@db/laravel
```

To try SQLite instead, the guide says to swap the `database-postgres` feature of
`laravel-rust` in `Cargo.toml` for `database-sqlite` and set
`DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc`.

### Committing the app

The app is a folder in this repository, so commit it on your branch and `git push` to offer
it for review, as with any desolate workspace. If `laravel new` made the app a git
repository of its own (`ls -a example-app` shows a `.git`), remove that inner `.git` first,
or git will record the folder as an empty submodule.

## A first session

1. **Tour the skeleton.** `src/routes/web.rs` and `src/routes/api.rs`, the handlers in
   `src/http/handlers/`, `database/migrations/`. What is recognisably Laravel, and what is
   recognisably Axum?
2. **Add a route and a handler** that returns JSON. Watch how fast (or not) the edit,
   compile, reload loop is.
3. **Add a migration and a model**, `laravel migrate`, and read and write it from your
   handler. Check the rows with `psql`.
4. **Write a test** for the handler with the framework's test helpers (`laravel::test`).
5. **Dispatch a queued job** and watch the worker that `laravel dev` started pick it up.

## Further afield

- **Broadcasting.** The `reverb` feature builds in a WebSocket server
  (`laravel reverb:start`); `src/routes/channels.rs` is where channels are authorised.
- **Validation and input.** How does `laravel::input` compare with Axum extractors and
  serde on their own?
- **What the macros write.** `cargo install cargo-expand`, then `cargo expand` on a
  handler or a model, and read what the framework generated.
- **Side by side.** If one of you knows Laravel in PHP, port one small controller and its
  test, and list what changed and why.
- **The claims.** The [benchmark post](https://laravel.com/blog/laravel-rust-benchmark) is
  there to be reproduced, or not.

Documentation: <https://laravel.com/rust/docs>.

## Outside desolate

The same `.devcontainer` works in VS Code Dev Containers and Codespaces.
`customizations.desolate` is ignored there.

## Troubleshooting

- **`laravel: command not found`.** The installer did not finish (the setup log says why).
  Run `curl -fsSL https://laravel.com/install.sh | sh`, then
  `sudo ln -sf ~/.laravel/bin/laravel /usr/local/bin/laravel`.
- **`laravel --version` does not start with `Laravel CLI`.** Something else named `laravel`
  is first on the PATH; this environment installs only the one above.
- **The framework wants a newer Rust than you have.** `rustup update stable`.
- **`laravel migrate` cannot connect.** Check `DATABASE_URL` in the app's `.env` names the
  host `db`, and that the database answers: `pg_isready -h db -U laravel`.
- **The page does not open at the workspace's address.** `desolate ports` lists what is
  being forwarded. A server that listens only on IPv6 loopback is not; if the dev server
  has a host setting, give it `0.0.0.0`.
- **Compiles are slow.** Under desolate the checkout is a share of a folder on your Mac. To
  build on the VM's own disk instead, `export CARGO_TARGET_DIR=/tmp/cargo-target` in the
  terminal you run `laravel dev` from. If the CLI then cannot find the binary it built,
  unset it again.
- **Starting over.** `laravel migrate` offers to create the database when it is missing.
  To drop everything: `psql postgres://laravel:laravel@db/postgres -c 'DROP DATABASE laravel'`.
- **A network allow-list.** If the domain's network is enforced, the installer and the
  build need `laravel.com`, `static.rust-lang.org`, `crates.io`, `static.crates.io`,
  `index.crates.io`, `registry.npmjs.org` and `nodejs.org`; `desolate net log <domain>`
  shows what was refused.
