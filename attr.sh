#!/bin/bash

echo -e "\n📊 Extraient atributs i deduint els tipus de dades (Datatypes)...\n"

shopt -s nullglob
fitxers=(*.csv)

if [ ${#fitxers[@]} -eq 0 ]; then
  echo "❌ No s'han trobat fitxers .csv en aquesta carpeta."
  exit 1
fi

for fitxer in "${fitxers[@]}"; do
  taula="${fitxer%.csv}"

  echo -e "🔹 \033[1;34mTaula: $taula\033[0m"

  # Llegim les dues primeres línies del fitxer (0: capçalera, 1: dades)
  # tr -d '\r' elimina els retorns de carro d'estil Windows
  IFS=$'\n' read -d '' -r capcalera dades < <(head -n 2 "$fitxer" | tr -d '\r')

  # Separem la capçalera i les dades per les comes i ho posem en arrays
  IFS=',' read -r -a columnes <<<"$capcalera"
  IFS=',' read -r -a valors <<<"$dades"

  # Recorrem cada columna
  for i in "${!columnes[@]}"; do
    col="${columnes[$i]}"
    val="${valors[$i]}"

    # Deduïm el datatype basant-nos en el valor de la primera fila
    if [[ -z "$val" ]]; then
      tipus="\033[1;31mVARCHAR\033[0m (Buit)"
    elif [[ "$val" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
      tipus="\033[1;32mDATE\033[0m"
    elif [[ "$val" =~ ^-?[0-9]+$ ]]; then
      tipus="\033[1;33mINT\033[0m"
    elif [[ "$val" =~ ^-?[0-9]+\.[0-9]+$ ]]; then
      tipus="\033[1;36mDECIMAL\033[0m"
    else
      # Si no és ni número ni data, assumim text
      tipus="\033[1;35mVARCHAR(255)\033[0m"
    fi

    # Mostrem el nom de la columna, el datatype deduït i el valor d'exemple
    echo -e "   - $col : $tipus \t(Exemple: $val)"
  done
  echo "-----------------------------------"
done

echo -e "✅ Extracció completada."
