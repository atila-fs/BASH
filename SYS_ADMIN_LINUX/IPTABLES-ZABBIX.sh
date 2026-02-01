#!/bin/bash
iptables -A INPUT -p tcp -m tcp --dport 10050 -j ACCEPT
iptables -I INPUT -p tcp -m tcp --dport 10050 -j ACCEPT
zbx_status=$(dpkg -l | grep 'zabbix-agent')
if [[ "$zbx_status" == *"zabbix-agent2"* ]]; then
    systemctl restart zabbix-agent2
    systemctl status zabbix-agent2
else
    systemctl restart zabbix-agent
    systemctl status zabbix-agent
fi