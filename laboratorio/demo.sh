#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
psql_demo(){ docker compose exec -T db psql -X -U demo -d seminario -v ON_ERROR_STOP=1 "$@"; }
run_migrations(){
 local folder=${1:-migrations} i file version checksum expected='' sep='' n=0 tmp
 local -a files hashes
 shopt -s nullglob
 files=("$folder"/V*.sql)
 ((${#files[@]} > 0)) || { echo 'Sem migrações'; return 1; }
 # Snapshot de arquivos: os bytes usados no hash são os mesmos executados.
 tmp=$(mktemp -d)
 for file in "${files[@]}"; do
  version=$(basename "$file" .sql); n=$((n+1))
  [[ "$version" == "$(printf 'V%03d' "$n")" ]] || { rm -rf "$tmp"; echo 'Sequência inválida'; return 1; }
  cp "$file" "$tmp/$version.sql"
  checksum=$(sha256sum "$tmp/$version.sql" | cut -d' ' -f1)
  hashes+=("$checksum")
  expected+="$sep('$version','$checksum')"; sep=','
 done
 # Um lock de sessão cobre o preflight e todas as versões; cada uma tem seu COMMIT.
 {
 cat <<SQL
SELECT pg_advisory_lock(812345);
CREATE TABLE IF NOT EXISTS public.schema_history (
 version text PRIMARY KEY, checksum text NOT NULL,
 applied_at timestamptz NOT NULL DEFAULT now());
CREATE TEMP TABLE expected(version text PRIMARY KEY, checksum text NOT NULL);
INSERT INTO expected VALUES $expected;
DO \$\$ BEGIN
 IF EXISTS (SELECT 1 FROM public.schema_history h LEFT JOIN expected e USING(version)
 WHERE e.version IS NULL OR e.checksum <> h.checksum) THEN
  RAISE EXCEPTION 'Versão ausente ou checksum divergente'; END IF;
 IF EXISTS (SELECT 1 FROM expected e WHERE e.version < (SELECT max(version) FROM public.schema_history)
 AND NOT EXISTS (SELECT 1 FROM public.schema_history h WHERE h.version=e.version)) THEN
  RAISE EXCEPTION 'Histórico não é um prefixo'; END IF;
END \$\$;
SQL
 for ((i=0;i<${#files[@]};i++)); do
  version=$(printf 'V%03d' "$((i+1))"); checksum=${hashes[$i]}
  cat <<SQL
BEGIN;
SELECT NOT EXISTS (SELECT 1 FROM public.schema_history WHERE version='$version') AS pending \gset
\if :pending
\echo Aplicando $version
SQL
  cat "$tmp/$version.sql"; printf '\n';
  printf "INSERT INTO public.schema_history(version,checksum) VALUES ('%s','%s');\n" "$version" "$checksum"
  printf '%s\n' '\else' '\echo Versão já aplicada' '\endif' 'COMMIT;'
 done
 echo 'SELECT pg_advisory_unlock(812345);'
 } > "$tmp/run.sql"
 local rc=0
 psql_demo < "$tmp/run.sql" || rc=$?
 rm -rf "$tmp"; return "$rc"
}
case "${1:-}" in
 init) docker compose up -d --wait; psql_demo < init.sql ;;
 migrate) run_migrations ;;
 verify) psql_demo < verify.sql ;;
 fail)
  run_migrations
  temp=$(mktemp -d); trap 'rm -rf "$temp"' EXIT
  cp migrations/*.sql "$temp/"; cp tests/V009.sql "$temp/"
  if run_migrations "$temp" > "$temp/log" 2>&1; then echo 'Falha esperada não ocorreu'; exit 1; fi
  cat "$temp/log"; grep -q 'fk_paciente' "$temp/log"
  psql_demo < verify.sql ;;
 tamper)
  run_migrations
  temp=$(mktemp -d); trap 'rm -rf "$temp"' EXIT
  cp migrations/*.sql "$temp/"; echo '-- alteração' >> "$temp/V002.sql"
  if run_migrations "$temp" > "$temp/log" 2>&1; then exit 1; fi
  grep 'checksum divergente' "$temp/log"; psql_demo < verify.sql ;;
 missing)
  run_migrations
  temp=$(mktemp -d); trap 'rm -rf "$temp"' EXIT
  cp migrations/*.sql "$temp/"; rm "$temp/V008.sql"
  if run_migrations "$temp" > "$temp/log" 2>&1; then exit 1; fi
  grep 'Versão ausente' "$temp/log"; psql_demo < verify.sql ;;
 parallel) run_migrations & a=$!; run_migrations & b=$!; wait "$a"; wait "$b"; psql_demo < verify.sql ;;
 reset) echo 'Remove apenas o ambiente Compose deste laboratório'; docker compose down -v ;;
 *) echo 'Uso: bash demo.sh {init|migrate|verify|fail|tamper|missing|parallel|reset}'; exit 1 ;;
esac
