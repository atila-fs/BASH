#!/bin/bash

echo "Qual serviço você deseja encerrar?"
read SERVICE
if [[ "$SERVICE" == "webserver" ]]; then
    WEB_PID=$(pgrep -f "gunicorn: master \[airflow-webserver\]")
    if [[ -n "$WEB_PID" ]]; then
        kill -9 $WEB_PID
        echo "Webserver (gunicorn) encerrado com sucesso."
    else
        echo "Processo webserver (gunicorn) não encontrado."
    fi
elif [[ "$SERVICE" == "scheduler" ]]; then
    SCHEDULER_PID=$(pgrep -f "airflow scheduler")
    if [[ -n "$SCHEDULER_PID" ]]; then
        kill -9 $SCHEDULER_PID
        echo "Scheduler encerrado com sucesso."
    else
        echo "Processo scheduler não encontrado."
    fi
else
    echo "Processo inexistente, não seria: webserver ou scheduler?"
fi