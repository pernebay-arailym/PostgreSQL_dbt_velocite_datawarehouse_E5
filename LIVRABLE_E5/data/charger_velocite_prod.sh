#!/usr/bin/env bash
# Crée la base source `velocite_prod` et charge les CSV.
# Usage : ./charger_velocite_prod.sh [base] [options psql]
#   ex  : ./charger_velocite_prod.sh velocite_prod -h localhost -p 5432 -U postgres
set -euo pipefail
cd "$(dirname "$0")"

BASE="${1:-velocite_prod}"
shift || true
PSQL=(psql -v ON_ERROR_STOP=1 "$@")

"${PSQL[@]}" -d postgres -tc "SELECT 1 FROM pg_database WHERE datname='${BASE}'" | grep -q 1 \
  || "${PSQL[@]}" -d postgres -c "CREATE DATABASE ${BASE}"

"${PSQL[@]}" -d "${BASE}" -f velocite_prod.sql

# L'ordre respecte les clés étrangères.
for t in stations velos abonnes trajets paiements interventions_maintenance; do
  echo "Chargement de ${t}..."
  "${PSQL[@]}" -d "${BASE}" -c "\copy ${t} FROM '${t}.csv' WITH (FORMAT csv, HEADER true)"
done

"${PSQL[@]}" -d "${BASE}" -c "ANALYZE"
echo "Terminé. Le fichier meteo_quotidienne.csv n'est pas dans la base : c'est une source CSV indépendante."
