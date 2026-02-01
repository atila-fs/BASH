#!/bin/bash

# Caminho do log
LOG_FILE="/etc/tomcat/logs/catalina.out"

# Palavras-chave para procurar (adicione as que quiser, separadas por "|")
PADROES="Error connecting to database|NullPointerException|OutOfMemoryError|SQLException|Can't close connection com.genexus.db.driver.GXConnection|Error   : Communications link failure"

# Formato de data para filtrar logs do dia
DATA_HOJE=$(date "+%Y-%m-%d")

# Parâmetro de uso
MODO=$1
QUANTIDADE=${2:-20}  # padrão: 20 erros, se não especificado

# Função: mostrar erros do dia
erros_do_dia() {
  echo "Buscando erros de hoje ($DATA_HOJE)..."
  grep -a "$DATA_HOJE" "$LOG_FILE" | grep -a -E "$PADROES"
}

# Função: mostrar últimos N erros
ultimos_erros() {
  echo "Buscando os últimos $QUANTIDADE erros no log..."
  grep -a -E "$PADROES" "$LOG_FILE" | tail -n "$QUANTIDADE"
}

# Lógica de decisão
case "$MODO" in
  --hoje)
    erros_do_dia
    ;;
  --ultimos)
    ultimos_erros
    ;;
  *)
    echo "Uso:"
    echo "  $0 --hoje             # Buscar erros do dia atual"
    echo "  $0 --ultimos [n]      # Buscar os últimos n erros (padrão: 20)"
    ;;
esac