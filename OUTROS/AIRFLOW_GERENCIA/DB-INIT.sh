#!/bin/bash
/usr/local/bin/airflow db init > /var/log/airflow/db-init.log
sleep 1s;
/usr/local/bin/airflow db migrate > /var/log/airflow/db-mig.log