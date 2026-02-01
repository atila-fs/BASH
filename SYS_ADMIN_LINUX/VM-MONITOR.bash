#!/bin/bash

# Uptime
uptime=$(uptime | awk '{print $3" "$4}' | sed 's/,//')

# Sessions
sessions=$(uptime | awk '{print $6}')

# SSH Logins
ssh_logins=$(who | grep "pts" | wc -l)

# Proc Numbers
proc_number=$(nproc | awk '{print $1}')

# System Load
load1=$(cat /proc/loadavg | awk '{print $1}')
load5=$(cat /proc/loadavg | awk '{print $2}')
load15=$(cat /proc/loadavg | awk '{print $3}')

# Processes
processes=$(ps aux | wc -l)
your_processes=$(ps aux | grep $USER | wc -l)

# CPU Usage per Process
cpu_usage=$(mpstat -P ALL | awk '{print $12}' | tail -n 1)

# Memory Total
memo=$(free -m | awk 'NR==2{print $2}')

# Memory Usage
mem_used=$(free -m | awk '/Mem:/ {print $3}')
mem_total=$(free -m | awk '/Mem:/ {print $2}')
mem_percent=$(awk "BEGIN {printf \"%.0f\",${mem_used}/${mem_total}*100}")
mem_bar=$(echo "obase=2;${mem_percent}/2" | bc | awk '{printf "%s", $0}')
mem_bar=$(printf "%-50s" "$mem_bar" | sed 's/0/=/g; s/1/=/g')
mem_text="[${mem_bar}] ${mem_percent}% ${mem_used}MB/${mem_total}MB"

# Disk Total
disk=$(df -h / | awk 'NR==2 {print $2}')

# Disk Usage
disk_used=$(df -h / | awk 'NR==2 {print $3}')
disk_total=$(df -h / | awk 'NR==2 {print $2}')
disk_percent=$(df -h / | awk 'NR==2 {print $5}')
disk_bar=$(echo "obase=2;${disk_percent::-1}/2" | bc | awk '{printf "%s", $0}')
disk_bar=$(printf "%-50s" "$disk_bar" | sed 's/0/=/g; s/1/=/g')
disk_text="[${disk_bar}] ${disk_percent} ${disk_used}/${disk_total}"

echo "=========================================================================================================================================="
echo " Uptime:            ${uptime}"
echo " Active Sessions:   ${sessions}"
echo " SSH Sessions:      ${ssh_logins} open sessions"
echo " vCPUS:             ${proc_number}"
echo " System load:       ${load1} (1min) ${load5} (5min) ${load15} (15min)"
echo " Processes:         ${processes} total, ${your_processes} yours"
echo " CPU Usage:         ${cpu_usage} %"
echo " Memory Total:      ${memo} MB"
echo " Memory Usage:      ${mem_text}"
echo " Disk Total:        ${disk}"
echo " Usage on /:        ${disk_text}"
echo "=========================================================================================================================================="

