#!/bin/bash

# Nome do arquivo que contém a lista de domínios
arquivo_dominios="sslDiscovery.json"

# Verifica se o arquivo existe
if [ ! -f "$arquivo_dominios" ]; then
    echo "O arquivo de domínios '$arquivo_dominios' não foi encontrado."
    exit 1
fi

# Loop através dos domínios no arquivo
while read -r dominio; do
    # Use o ping e capture a saída em uma variável
    resultado_ping=$(ping -c 1 "$dominio" 2>&1)

    # Verifique se a saída contém "Name or service not known"
    if echo "$resultado_ping" | grep -q "Name or service not known"; then
        echo "$dominio - FAIL"
    else
        echo "$dominio - OK"
    fi
done < "$arquivo_dominios"

