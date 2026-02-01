#!/bin/bash
set -e

curl -sfL https://get.k3s.io | sh -
systemctl status k3s
kubectl get nodes