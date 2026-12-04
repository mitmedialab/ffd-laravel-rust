#!/usr/bin/env bash
# Runs once, as the container's user, after the devcontainer is created.
# Never fails the workspace: each step that does not work says what to run.
set -uo pipefail

echo "== system packages (TLS and Postgres headers for crates that want them, psql)"
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -q &&
	sudo apt-get install -y -q --no-install-recommends \
		build-essential pkg-config libssl-dev libpq-dev postgresql-client ||
	echo "!! apt failed; run the apt-get lines in .devcontainer/post-create.sh by hand"

echo
echo "== the Laravel CLI (https://laravel.com/rust/docs/installation)"
if [ ! -x "$HOME/.laravel/bin/laravel" ]; then
	curl -fsSL https://laravel.com/install.sh | sh ||
		echo "!! the installer failed; run: curl -fsSL https://laravel.com/install.sh | sh"
fi
# The installer puts it in ~/.laravel/bin. Link it where every shell finds it.
if [ -x "$HOME/.laravel/bin/laravel" ]; then
	sudo ln -sf "$HOME/.laravel/bin/laravel" /usr/local/bin/laravel
fi

echo
echo "== versions"
rustc --version 2>&1
cargo --version 2>&1
echo "node $(node --version 2>&1)"
laravel --version 2>&1 || echo "laravel: not installed (see above)"
pg_isready -h db -U laravel -d laravel 2>&1 || echo "!! Postgres at host 'db' is not answering yet"

cat <<'EOF'

Ready. Next, in a terminal:

  scripts/new-app.sh example-app      # laravel new, pointed at this workspace's Postgres
  cd example-app
  laravel migrate
  laravel dev                         # port 8000

README.md has the rest.
EOF
exit 0
