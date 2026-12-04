#!/usr/bin/env bash
# scripts/new-app.sh <name> [more `laravel new` flags]
#
# `laravel new <name> --rust`, then point the new app's .env at the Postgres
# that runs beside this devcontainer (host `db`, not 127.0.0.1).
set -euo pipefail

if [ $# -lt 1 ]; then
	echo "usage: scripts/new-app.sh <name> [laravel new flags]" >&2
	exit 2
fi
name="$1"
shift

DATABASE_URL="${DEV_DATABASE_URL:-postgres://laravel:laravel@db/laravel}"

cd "$(dirname "${BASH_SOURCE[0]}")/.."
laravel new "$name" --rust "$@"

env_file="$name/.env"
if [ ! -f "$env_file" ]; then
	echo "!! $env_file was not made; set DATABASE_URL=$DATABASE_URL in the app's environment yourself" >&2
	exit 1
fi

cp "$env_file" "$env_file.orig"
if grep -q '^DATABASE_URL=' "$env_file"; then
	sed -i "s|^DATABASE_URL=.*|DATABASE_URL=$DATABASE_URL|" "$env_file"
else
	printf '\nDB_CONNECTION=postgres\nDATABASE_URL=%s\n' "$DATABASE_URL" >>"$env_file"
fi

echo
echo "$env_file now has DATABASE_URL=$DATABASE_URL (the original is $env_file.orig)."
echo "next: cd $name && laravel migrate && laravel dev"
