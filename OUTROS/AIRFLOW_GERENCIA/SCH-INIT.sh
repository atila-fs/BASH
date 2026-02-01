#!/bin/bash
/usr/local/bin/airflow scheduler > /var/log/airflow/sch.log 2>&1 &