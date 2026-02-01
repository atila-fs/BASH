#!/bin/bash

# Ajustar o arquivo de log para a data que está rodando o script
LOG="/etc/tomcat/logs/localhost_access_log.2025-06-19.txt"

# Incluir aqui os endpoints maliciosos, pode incluir varios só dividir os mesmos com | dentro das ().
PADROES='(eval-stdin\.php|vendor/phpunit|/laravel/|/yii/|/zend/|/V2/)'

echo "IPs suspeitos encontrados no log:"
grep -E "$PADROES" "$LOG" | awk '{print $1}' | sort | uniq -c | sort -nr