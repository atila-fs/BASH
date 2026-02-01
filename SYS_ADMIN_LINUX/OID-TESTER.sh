#!/bin/bash

# Função para tratar a saída quando o usuário pressiona Ctrl+C
trap "echo -e '\nSaindo do oid-tester. FODA-SE!'; exit" SIGINT

echo "=============================="
echo "   Bem-vindo ao oid-tester    "
echo "=============================="

# Solicita o host
read -p "Informe o host que gostaria de realizar os testes: " HOST

# Validação simples do host
if [[ -z "$HOST" ]]; then
    echo "Host não pode estar vazio. PCD..."
    exit 1
fi

# Solicita a community
read -p "Informe a community: " COMMUNITY

# Validação simples da community
if [[ -z "$COMMUNITY" ]]; then
    echo "Community não pode estar vazia. PCD..."
    exit 1
fi

echo ""
echo "Configurações recebidas:"
echo "Host: $HOST"
echo "Community: $COMMUNITY"
echo "=============================="

# Loop para solicitar OID e realizar snmpwalk
while true; do
    read -p "Informe a OID para testar: " OID

    # Validação simples da OID
    if [[ -z "$OID" ]]; then
        echo "OID não pode estar vazia. PCD..."
        continue
    fi

    echo "Executando snmpwalk para OID: $OID"
    snmpwalk -v2c -c "$COMMUNITY" "$HOST" "$OID"

    echo ""
    read -p "Pressione Enter para uma nova consulta ou Ctrl+C para sair..."
    echo ""
done