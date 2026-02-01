#!/bin/bash
/usr/local/bin/airflow webserver -p 8080 > /var/log/airflow/ws.log 2>&1 &