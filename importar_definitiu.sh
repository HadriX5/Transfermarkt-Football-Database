#!/bin/bash

# --- CONFIGURACIÓ ---
USUARI="root"
BD="transfermarkt_db"
# ---------------------

# Demanem la contrasenya UNA sola vegada al principi (s'ocultarà mentre escrius)
read -s -p "🔑 Introdueix la contrasenya de MySQL (o prem Enter si no en tens): " PASS
echo -e "\n🚀 Iniciant importació automàtica i ordenada..."

FITXERS=(
  "countries.csv" "competitions.csv" "national_teams.csv"
  "clubs.csv" "players.csv" "games.csv" "club_games.csv"
  "appearances.csv" "game_events.csv" "game_lineups.csv"
  "player_valuations.csv" "transfers.csv"
)

for fitxer in "${FITXERS[@]}"; do
  if [ -f "$fitxer" ]; then
    taula="${fitxer%.csv}"
    echo "📥 Important $fitxer a la taula $taula..."

    # Passem la variable de la contrasenya aquí (--password="$PASS")
    mysqlimport --user=$USUARI --password="$PASS" --local \
      --fields-terminated-by=',' \
      --fields-optionally-enclosed-by='"' \
      --ignore-lines=1 \
      $BD "$fitxer"

    if [ $? -eq 0 ]; then
      echo "✅ $taula carregada correctament."
    else
      echo "❌ Error a l'importar $taula."
    fi
  else
    echo "⚠️  Fitxer $fitxer no trobat a la carpeta, saltant..."
  fi
done

echo "🏁 Procés acabat!"
