#!/bin/bash

# Arquivo que guarda os IPs bloqueados
IPLIST="./blocked_ips.txt"

# Função para aplicar regras iptables para cada IP da lista
apply_blocks() {
  echo "Aplicando bloqueios iptables..."
  while read -r ip; do
    # Verifica se a regra já existe para não duplicar
    if ! sudo iptables -C INPUT -s "$ip" -j DROP &>/dev/null; then
      sudo iptables -A INPUT -s "$ip" -j DROP
      echo "Bloqueado IP: $ip"
    else
      echo "IP $ip já está bloqueado"
    fi
  done < "$IPLIST"
}

# Função para adicionar um IP à lista
add_ip() {
  local new_ip=$1
  if grep -Fxq "$new_ip" "$IPLIST" 2>/dev/null; then
    echo "IP $new_ip já está na lista"
  else
    echo "$new_ip" >> "$IPLIST"
    echo "IP $new_ip adicionado à lista"
  fi
}

# Função para mostrar IPs bloqueados no arquivo
show_list() {
  echo "IPs na lista de bloqueio:"
  if [[ -f "$IPLIST" ]]; then
    cat "$IPLIST"
  else
    echo "(Lista vazia)"
  fi
}

# Interface simples de menu
case "$1" in
  add)
    if [[ -z "$2" ]]; then
      echo "Uso: $0 add <ip>"
      exit 1
    fi
    add_ip "$2"
    ;;
  apply)
    if [[ ! -f "$IPLIST" ]]; then
      echo "Arquivo $IPLIST não existe. Nenhum IP para bloquear."
      exit 1
    fi
    apply_blocks
    ;;
  list)
    show_list
    ;;
  *)
    echo "Uso: $0 {add <ip>|apply|list}"
    echo "  add <ip>  - adiciona IP à lista"
    echo "  apply     - aplica bloqueios do iptables para IPs na lista"
    echo "  list      - mostra lista de IPs bloqueados"
    ;;
esac