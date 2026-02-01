#!/bin/bash
for cert in cert_*.crt; do
  echo "===== $cert ====="
  openssl x509 -in "$cert" -noout -subject -issuer -dates
done