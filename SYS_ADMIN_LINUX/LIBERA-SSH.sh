#!/bin/bash

# Habilita o commit de regras sem confirmação
ufw --force enable

# Libera o SSH <Servidor de Destino> <Porta>
ufw allow from 172.30.60.81 to any port 22

# Valida as regras
ufw status numbered