#!/bin/bash

echo "Qual serviço você deseja encerrar?"
read SERVICE
if [[ "$SERVICE" == "webserver" ]]; then
    WEB_PID=$(pgrep -f "gunicorn.*airflow-webserver|airflow-webserver|/usr/local/bin/airflow webserver -p 8080")
    if [[ -n "$WEB_PID" ]]; then
        echo "Encerrando processos do webserver..."
        kill -9 $WEB_PID
        echo "Webserver encerrado com sucesso."
    else
        echo "Processo webserver não encontrado."
    fi
elif [[ "$SERVICE" == "scheduler" ]]; then
    SCHEDULER_PID=$(pgrep -f "airflow scheduler|/usr/local/bin/airflow scheduler")
    if [[ -n "$SCHEDULER_PID" ]]; then
        echo "Encerrando processos do scheduler..."
        kill -9 $SCHEDULER_PID
        echo "Scheduler encerrado com sucesso."
    else
        echo "Processo scheduler não encontrado."
    fi
else
    echo "Processo inexistente, não seria: webserver ou scheduler?"
fi