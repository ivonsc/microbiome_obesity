#!/bin/bash

# Extraer columna 7, saltar encabezado, y procesar cada URL por separado
awk -F"," 'NR>1 {print $7}' filtered_filereport.csv | head -n 100 | while read -r url_field; do
    # Separar en URLs individuales si hay separadas por ;
    IFS=';' read -ra urls <<< "$url_field"
    for url in "${urls[@]}"; do
        # Cambiar a ftp:// si es necesario
        if [[ "$url" == ftp* ]]; then
            echo "Downloading: $url"
            wget -c -P /media/ivon/1F08-57AD/input_data "$url"
        else
            echo "Skipping malformed URL: $url"
        fi
    done
done
