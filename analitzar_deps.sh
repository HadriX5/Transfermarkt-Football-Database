#!/bin/bash

echo -e "\n🔍 Analitzant les capçaleres dels CSV per deduir dependències...\n"

# Comprovem si hi ha fitxers CSV
shopt -s nullglob
fitxers=(*.csv)

if [ ${#fitxers[@]} -eq 0 ]; then
  echo "❌ No s'han trobat fitxers .csv en aquesta carpeta."
  exit 1
fi

for fitxer in "${fitxers[@]}"; do
  taula="${fitxer%.csv}"

  # Llegim la primera línia (capçalera) i canviem les comes per espais
  capcalera=$(head -n 1 "$fitxer" | tr -d '\r' | tr ',' ' ')

  dependents=()

  # Recorrem cada columna de la capçalera
  for columna in $capcalera; do
    # Busquem patrons típics de Transfermarkt

    if [[ "$columna" == *"country_id"* ]] && [[ "$taula" != "countries" ]]; then
      dependents+=("countries")
    fi

    if [[ "$columna" == *"competition_id"* ]] && [[ "$taula" != "competitions" ]]; then
      dependents+=("competitions")
    fi

    if [[ "$columna" == *"club_id"* ]] && [[ "$taula" != "clubs" ]]; then
      dependents+=("clubs")
    fi

    if [[ "$columna" == *"player_id"* ]] && [[ "$taula" != "players" ]] && [[ "$taula" != "player_valuations" ]]; then
      dependents+=("players")
    fi
  done

  # Mostrar resultats
  if [ ${#dependents[@]} -gt 0 ]; then
    # Eliminar duplicats (AQUÍ ESTAVA L'ERROR)
    deps_uniques=$(echo "${dependents[@]}" | tr ' ' '\n' | sort -u | tr '\n' ' ')
    echo -e "📄 \033[1;36m$taula.csv\033[0m té columnes que apunten cap a: \033[1;33m$deps_uniques\033[0m"
  else
    echo -e "📄 \033[1;36m$taula.csv\033[0m: \033[1;32mCap dependència detectada (Sembla una Taula Mestra)\033[0m"
  fi

done

echo -e "\n✅ Anàlisi completada. L'ordre d'importació hauria d'anar des de les Taules Mestres fins a les que tenen més dependències.\n"
