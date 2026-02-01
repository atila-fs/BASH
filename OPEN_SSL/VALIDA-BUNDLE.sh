#!/bin/bash
csplit -sz  /etc/ssl/ssl-bundle.crt '/-----BEGIN CERTIFICATE-----/' '{*}'
for i in xx*; do mv "$i" "cert_$i.crt"; done