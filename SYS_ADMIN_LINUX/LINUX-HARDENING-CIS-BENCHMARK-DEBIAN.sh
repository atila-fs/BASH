#!/bin/bash

# Nome: CIS-LINUX-HARDENING
# Descrição: Script de automação para aplicação de hardening de servidores linux baseado no CIS benchmark.
# Aplicavél para distros baseadas em RHEL ou baseadas em Debian.
# OBS: Script ajustável por ambiente.
#############################################################################################
# Esse script foi configurado em 37 passos onde o mesmo executa as seguintes configurações: #
#############################################################################################
# Passo 0: Documentar as informações do host
# Passo 1: Instala ferramentas basicas para gerenciamento do servidor
# Passo 2: Criar os diretórios de gerenciamento do servidor
# Passo 3: Automatiza a execução do restart efetuado pelo "needrestart" para sempre que um pacote for instalado o mesmo não rodar com lib ou bin desatualizado
# Passo 4: Desabilita as atualizações automaticas de kernel
# Passo 5: Proteção do BIOS
# Passo 6: Criptografia do disco rígido
# Passo 7: Particionamento do disco
# Passo 8: Bloquear o diretório de boot
# Passo 9: Desativar o uso de USB
# Passo 10: Atualizar o sistema
# Passo 11: Verificar os pacotes instalados
# Passo 12: Instala o Qualys na VM
# Passo 13: Instala o Zabbix na VM
# Passo 14: Instala o Trend na VM
# Passo 15: Configura o timeout de sessão
# Passo 16: Configura o banner de aviso
# Passo 17: Verificar as portas abertas
# Passo 18: Segurança do SSH
# Passo 19: Configura o NTP
# Passo 20: Ativar o SELinux
# Passo 21: Configurar parâmetros de rede
# Passo 22: Gerenciar políticas de senha
# Passo 23: Permissões e verificações
# Passo 24: Reforço adicional do processo de distribuição
# Passo 25: Remover serviços desnecessários
# Passo 26: Verificar a segurança dos arquivos-chave
# Passo 27: Permitir apenas root para acessar o CRON
# Passo 28: Desabilitar o Xwindow
# Passo 29: Minimizar a instalação de pacotes
# Passo 30: Verificar contas com senhas vazias
# Passo 31: Monitorar atividades do usuário
# Passo 32: Instalar e configurar fail2ban
# Passo 33: Detecção de rootkits
# Passo 34: Monitorar logs do sistema
# Passo 35: Configura o UFW
# Passo 36: Ativar autenticação LDAP
# Passo 37: Ativar autenticação de dois fatores

#####################################################################################################################
#================================ Função para exibir ASCII art e informações do menu ===============================#
#####################################################################################################################

show_menu() {
  clear
  echo "==================================================="
  echo "LINUX Hardening - CIS Benchmark"
  echo "==================================================="
  echo "Usuário: $(whoami)"
  echo "Data e Hora de Execução: $(date '+%Y-%m-%d %H:%M:%S')"
  echo "==================================================="
  echo "Escolha a opção de hardening:"
  echo ""
  echo "1. Aplicar Hardening para distros Ubuntu/Debian"
  echo "2. Sair"
  echo "==================================================="
}

# Função para o script de hardening Ubuntu/Debian
harden_ubuntu_debian() {
    echo "Aplicando o Hardening ao Sistema Linux Ubuntu/Debian..."

#####################################################################################################################
#================================================ Start do hardening ===============================================#
#####################################################################################################################
   
    # Passo 0: Documentar as informações do host
    echo -e "\e[33mPasso 0: Documentando as informações do host\e[0m"
    echo "Hostname: $(hostname)"
    echo "Versão do Kernel: $(uname -r)"
    echo "Distribuição: $(lsb_release -d | cut -f2)"
    echo "Informações da CPU: $(lscpu | grep 'Modelo')"
    echo "Informações de memória: $(free -h | awk '/Mem/{print $2}')"
    echo "Informações do disco: $(lsblk | grep disco)"
    echo ""
    
    # Passo 1: Instala ferramentas basicas para gerenciamento do servidor
    echo -e "\e[33mPasso 1: Instala ferramentas basicas para gerenciamento do servidor...\e[0m"
    apt-get update
    apt-get install jq -y
    apt-get install net-tools -y
    apt-get install tree -y
    apt-get install auditd -y
    echo ""

    # Passo 2: Criar os diretórios de gerenciamento do servidor
    echo -e "\e[33mPasso 2: Criando os diretórios de gerenciamento básico do servidor...\e[0m"
    mkdir -p "$HOME/downloads"
    mkdir -p "$HOME/backups"
    mkdir -p "$HOME/scripts"
    echo ""

    # Passo 3: Automatiza a execução do restart efetuado pelo "needrestart" para sempre que um pacote for instalado o mesmo não rodar com lib ou bin desatualizado
    echo -e "\e[33mPasso 3: Ajustando o needrestart...\e[0m"  
    cp /etc/needrestart/needrestart.conf /home/$HOME/backups
    sudo sed -i 's/#$nrconf{restart} = '"'"'i'"'"';/$nrconf{restart} = '"'"'a'"'"';/g' /etc/needrestart/needrestart.conf
    cat /etc/needrestart/needrestart.conf | grep $nrconf{restart}
    sleep 3s;
    echo ""
  
    # Passo 4: Desabilita as atualizações automaticas de kernel
    echo -e "\e[33mPasso 4: Desabilitando as atualizações automaticas de kernel...\e[0m"   
    cp /etc/apt/apt.conf.d/20auto-upgrades /home/safeweb/backups/
    apt-config dump APT::Periodic::Update-Package-Lists
    apt-config dump APT::Periodic::Unattended-Upgrade
    sed -i 's/APT::Periodic::Update-Package-Lists "1";/APT::Periodic::Update-Package-Lists "0";/' /etc/apt/apt.conf.d/20auto-upgrades
    sed -i 's/APT::Periodic::Unattended-Upgrade "1";/APT::Periodic::Unattended-Upgrade "0";/' /etc/apt/apt.conf.d/20auto-upgrades
    apt-config dump APT::Periodic::Update-Package-Lists
    apt-config dump APT::Periodic::Unattended-Upgrade
    sudo systemctl stop unattended-upgrades.service ; sudo systemctl disable unattended-upgrades.service
    sudo systemctl status unattended-upgrades.service
    echo ""
 
    # Passo 5: Proteção do BIOS
    echo -e "\e[33mPasso 5: Proteção do BIOS\e[0m"
    echo "Verificando se a proteção do BIOS está ativada..."
    if [ -f /sys/devices/system/cpu/microcode/reload ]; then
      echo "A proteção do BIOS está ativada"
    else
      echo "A proteção do BIOS não está ativada"
    fi
    echo ""
 
    # Passo 6: Criptografia do disco rígido
    echo -e "\e[33mPasso 6: Criptografia do disco rígido\e[0m"
    echo "Verificando se a criptografia do disco rígido está ativada..."
    if [ -d /etc/luks ]; then
      echo "A criptografia do disco rígido está ativada"
    else
      echo "A criptografia do disco rígido não está ativada"
    fi
    echo ""
 
    # Passo 7: Particionamento do disco
    # echo -e "\e[33mPasso 7: Particionamento do disco\e[0m"
    # echo "Verificando se o particionamento do disco já foi feito..."
    # if [ -d /home -a -d /var -a -d /usr ]; then
    #  echo "O particionamento do disco já foi feito"
    # else
    #  echo "O particionamento do disco não foi feito ou está incompleto"
    # fi
    # sudo fdisk /dev/sda
    # sudo mkfs.ext4 /dev/sda1
    # sudo mkswap /dev/sda2
    # sudo swapon /dev/sda2
    # sudo mount /dev/sda1 /mnt
    # echo
 
    # Passo 8: Bloquear o diretório de boot
    echo -e "\e[33mPasso 8: Bloquear o diretório de boot\e[0m"
    echo "Bloqueando o diretório de boot..."
    sudo chmod 700 /boot
    echo ""
 
    # Passo 9: Desativar o uso de USB
    echo -e "\e[33mPasso 9: Desativar o uso de USB\e[0m"
    echo "Desativando o uso de USB..."
    echo 'blacklist usb-storage' | sudo tee /etc/modprobe.d/blacklist-usbstorage.conf
    echo ""
 
    # Passo 10: Atualizar o sistema
    echo -e "\e[33mPasso 10: Atualizar o sistema\e[0m"
    sudo apt-get update && sudo apt-get upgrade -y
    echo ""
 
    # Passo 11: Verificar os pacotes instalados
    echo -e "\e[33mPasso 11: Verificar os pacotes instalados\e[0m"
    dpkg --get-selections | grep -v deinstall
    echo ""
    
    # Passo 13: Instala o Zabbix na VM
    echo -e "\e[33mPasso 13: Instalando o Zabbix na VM\e[0m"
    echo "Ajustando dependencias..."
    echo "deb http://security.ubuntu.com/ubuntu focal-security main" | sudo tee /etc/apt/sources.list.d/focal-security.list
    sudo apt-get update
    sudo apt-get install libssl1.1
    sudo wget https://repo.zabbix.com/zabbix/6.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.0-4+ubuntu22.04_all.deb
    sudo dpkg -i zabbix-release_6.0-4+ubuntu22.04_all.deb
    sudo apt update
    sudo apt install -y zabbix-agent2
    sudo systemctl restart zabbix-agent2
    sudo systemctl enable zabbix-agent2
    sudo sed -i "s/^Server=127\.0\.0\.1$/Server=$ZBX_PRX/" /etc/zabbix/zabbix_agent2.conf
    sudo sed -i "s/^ServerActive=127\.0\.0\.1$/ServerActive=$ZBX_PRX/" /etc/zabbix/zabbix_agent2.conf
    hostname=$(hostname)
    sudo sed -i "s/^Hostname=Zabbix server$/Hostname=$hostname/" /etc/zabbix/zabbix_agent2.conf
    if [ -d "/etc/zabbix" ] && sudo systemctl status zabbix-agent2 && [ $? -eq 0 ]; then
      echo "Zabbix Agente instalado com sucesso."
    else
      echo "Erro ao instalar o Zabbix Agente."
    fi
    echo ""
      
    # Passo 15: Configura o timeout de sessão
    echo -e "\e[33mPasso 15: Configurando o timeout de sessão...\e[0m"
    TMOUT=300
    echo "TMOUT=$TMOUT" >> ~/.bashrc
    source ~/.bashrc
    echo "TMOUT=$TMOUT" | sudo tee -a /etc/profile
    source /etc/profile
    cat ~/.bashrc | grep TMOUT=
    sudo cat /etc/profile | grep TMOUT=
    echo ""

    # Passo 16: Configura o banner de aviso
    echo -e "\e[33mPasso 16: Configurando o banner de aviso...\e[0m"
    echo "============================================================================================================================================================="
    echo "ESTE SISTEMA E DE USO PRIVATIVO. SUA UTILIZACAO POR PESSOAS NAO AUTORIZADAS E TERMINANTEMENTE PROIBIDA."
    echo "TODOS OS ACESSOS SAO REGISTRADOS E MONITORADOS."
    echo "PERMANECENDO CONECTADO VOCE AUTOMATICAMENTE ACEITA ESSA CONDICAO E PODERA SER PENALIZADO DE ACORDO COM A POLITICA DE SEGURANCA E COM A LEGISLACAO VIGENTE."
    echo "=============================================================================================================================================================" | sudo tee /etc/motd
    sudo sed -i '/^#Banner none/s/^#//' /etc/ssh/sshd_config
    sudo sed -i 's/^Banner .*/Banner \/etc\/mybanner/' /etc/ssh/sshd_config
    echo "============================================================================="
    echo   SISTEMA DE USO PRIVATIVO. ACESSO NAO AUTORIZADO E TERMINANTEMENTE PROIBIDO
    echo "=============================================================================" | sudo tee /etc/mybanner
    sudo systemctl restart ssh
    cat /etc/motd
    cat /etc/ssh/sshd_config | grep Banner
    cat /etc/mybanner
    echo ""

    # Passo 17: Verificar as portas abertas
    echo -e "\e[33mPasso 17: Verificar as portas abertas\e[0m"
    sudo netstat -tulpn
    echo ""
 
    # Passo 18: Segurança do SSH
    echo -e "\e[33mPasso 18: Reforçar a segurança do SSH\e[0m"
    ssh_internal_ip=$(hostname -I | awk '{print $1}')
    echo "IP que foi reconhecido: $ssh_internal_ip"
    sudo sed -i 's/^#ListenAddress .*$/ListenAddress '"$ssh_internal_ip"'/' /etc/ssh/sshd_config
    sudo systemctl restart sshd
    sudo systemctl status sshd
    ss -tulpn | grep :22
    echo ""
 
    # Passo 19: Configura o NTP
    echo -e "\e[33mPasso 19: Configurando o NTP utilizando o Chrony...\e[0m"
    sudo timedatectl set-timezone America/Sao_Paulo
    sudo localectl set-locale LC_TIME=pt_BR.UTF-8
    sudo locale-gen
    sudo systemctl restart chrony
    sudo systemctl status chrony
    date
    sleep 3s;
    sudo sed -i '/^pool/d' /etc/chrony/chrony.conf
    echo "# NTP POOL SYNC SOURCE #" | sudo tee -a /etc/chrony/chrony.conf
    echo "pool $NTP1 iburst maxsources 4" | sudo tee -a /etc/chrony/chrony.conf
    echo "pool $NTP2 iburst maxsources 4" | sudo tee -a /etc/chrony/chrony.conf
    sudo systemctl restart chronyd
    cat /etc/chrony/chrony.conf | grep '^pool'
    sleep 3s;
    chronyc sources
    sleep 3s;
    echo ""

    # Passo 20: Ativar o SELinux
    echo -e "\e[33mPasso 20: Ativar o SELinux\e[0m"
    echo "Verificando se o SELinux está instalado..."
    if [ -f /etc/selinux/config ]; then
      echo "O SELinux já está instalado"
    else
      echo "O SELinux não está instalado, instalando agora..."
      sudo apt-get install policycoreutils selinux-utils selinux-basics -y
    fi
    echo "Ativando o SELinux..."
    sudo selinux-activate
    echo ""
 
    # Passo 21: Configurar parâmetros de rede
    echo -e "\e[33mPasso 21: Configurar parâmetros de rede\e[0m"
    echo "Configurando parâmetros de rede..."
    sudo sysctl -p
    echo ""
 
    # Passo 22: Gerenciar políticas de senha
    echo -e "\e[33mPasso 22: Gerenciar políticas de senha\e[0m"
    echo "Modificando as políticas de senha..."
    sudo sed -i 's/PASS_MAX_DAYS\t99999/PASS_MAX_DAYS\t90/g' /etc/login.defs
    sudo sed -i 's/PASS_MIN_DAYS\t0/PASS_MIN_DAYS\t7/g' /etc/login.defs
    sudo sed -i 's/PASS_WARN_AGE\t7/PASS_WARN_AGE\t14/g' /etc/login.defs
    echo ""
 
    # Passo 23: Permissões e verificações
    echo -e "\e[33mPasso 23: Permissões e verificações\e[0m"
    echo "Configurando as permissões corretas em arquivos sensíveis..."
    sudo chmod 700 /etc/shadow /etc/gshadow /etc/passwd /etc/group
    sudo chmod 600 /boot/grub/grub.cfg
    sudo chmod 644 /etc/fstab /etc/hosts /etc/hostname /etc/timezone /etc/bash.bashrc
    echo "Verificando a integridade dos arquivos do sistema..."
    sudo debsums -c
    echo ""
 
    # Passo 24: Reforço adicional do processo de distribuição
    echo -e "\e[33mPasso 24: Reforço adicional do processo de distribuição\e[0m"
    echo "Desabilitando despejos de núcleo..."
    sudo echo '* hard core 0' | sudo tee /etc/security/limits.d/core.conf
    echo "Restringindo o acesso aos logs do kernel..."
    sudo chmod 640 /var/log/kern.log
    echo "Configurando as permissões corretas nos scripts de inicialização..."
    sudo chmod 700 /etc/init.d/*
    echo ""
 
    # Passo 25: Remover serviços desnecessários
    echo -e "\e[33mPasso 25: Remover serviços desnecessários\e[0m"
    echo "Removendo serviços desnecessários..."
    sudo apt-get purge rpcbind rpcbind-* -y
    sudo apt-get purge nis -y
    echo ""
 
    # Passo 26: Verificar a segurança dos arquivos-chave
    echo -e "\e[33mPasso 26: Verificar a segurança dos arquivos-chave\e[0m"
    echo "Verificando a segurança dos arquivos-chave..."
    sudo find /etc/ssh -type f -name 'ssh_host_*_key' -exec chmod 600 {} \;
    echo ""
 
    # Passo 27: Permitir apenas root para acessar o CRON
    echo -e "\e[33mPasso 27: Restringir o acesso ao CRON\e[0m"
    echo "Permitindo apenas root para acessar o CRON..."
    sudo chmod 600 /etc/crontab
    sudo chown root:root /etc/crontab
    sudo chmod 600 /etc/cron.hourly/*
    sudo chmod 600 /etc/cron.daily/*
    sudo chmod 600 /etc/cron.weekly/*
    sudo chmod 600 /etc/cron.monthly/*
    sudo chmod 600 /etc/cron.d/*
    echo ""
 
    # Passo 28: Desabilitar o Xwindow
    echo -e "\e[33mPasso 28: Desabilitar o Xwindow\e[0m"
    echo "Desabilitando o Xwindow..."
    sudo systemctl set-default multi-user.target
    echo ""
 
    # Passo 29: Minimizar a instalação de pacotes
    echo -e "\e[33mPasso 29: Minimizar a instalação de pacotes\e[0m"
    echo "Instalando apenas pacotes essenciais..."
    sudo apt-get install --no-install-recommends -y systemd-sysv apt-utils
    sudo apt-get --purge autoremove -y
    echo ""
 
    # Passo 30: Verificar contas com senhas vazias
    echo -e "\e[33mPasso 30: Verificar contas com senhas vazias\e[0m"
    echo "Verificando contas com senhas vazias..."
    sudo awk -F: '($2 == "" ) {print}' /etc/shadow
    echo ""
 
    # Passo 31: Monitorar atividades do usuário
    echo -e "\e[33mPasso 31: Monitorar atividades do usuário\e[0m"
    echo "Instalando auditd para monitoramento de atividades do usuário..."
    sudo apt-get install auditd -y
    echo "Configurando o auditd..."
    sudo echo "-w /var/log/auth.log -p wa -k authentication" | sudo tee -a /etc/audit/rules.d/audit.rules
    sudo echo "-w /etc/passwd -p wa -k password-file" | sudo tee -a /etc/audit/rules.d/audit.rules
    sudo echo "-w /etc/group -p wa -k group-file" | sudo tee -a /etc/audit/rules.d/audit.rules
    sudo systemctl restart auditd
    echo ""
 
    # Passo 32: Instalar e configurar fail2ban
    echo -e "\e[33mPasso 32: Instalar e configurar fail2ban\e[0m"
    echo "Instalando fail2ban..."
    sudo apt-get install fail2ban -y
    echo "Configurando fail2ban..."
    sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
    sudo sed -i 's/bantime  = 10m/bantime  = 1h/g' /etc/fail2ban/jail.local
    sudo sed -i 's/maxretry = 5/maxretry = 3/g' /etc/fail2ban/jail.local
    sudo systemctl enable fail2ban
    sudo systemctl start fail2ban
    echo ""
 
    # Passo 33: Detecção de rootkits
    echo -e "\e[33mPasso 33: Instalando e executando a detecção de rootkits...\e[0m"
    sudo apt-get install rkhunter
    sudo rkhunter --update
    sudo rkhunter --propupd
    sudo rkhunter --check
    echo
 
    # Passo 34: Monitorar logs do sistema
    echo -e "\e[33mPasso 34: Monitorar logs do sistema\e[0m"
    echo "Instalando logwatch para monitoramento de logs do sistema..."
    sudo apt-get install logwatch -y
    echo ""

    # Passo 37: Ativar autenticação de dois fatores
    echo -e "\e[33mPasso 37: Ativar autenticação de dois fatores\e[0m"
    echo "Instalando o Google Authenticator para autenticação de dois fatores..."
    sudo apt-get install libpam-google-authenticator -y
    echo "Ativando autenticação de dois fatores..."
    sudo google-authenticator
    echo "Editando as configurações do PAM para autenticação de dois fatores..."
    sudo sed -i 's/ChallengeResponseAuthentication no/ChallengeResponseAuthentication yes/g' /etc/ssh/sshd_config
    sudo sed -i 's/UsePAM no/UsePAM yes/g' /etc/ssh/sshd_config
    sudo sed -i 's/#auth required pam_google_authenticator.so/auth required pam_google_authenticator.so/g' /etc/pam.d/sshd
    sudo systemctl reload sshd
    echo ""
 
    echo -e "\e[32mHardening concluído!\e[0m"
}

#####################################################################################################################
#================================================ Fim do hardening =================================================#
#####################################################################################################################


# Menu principal
while true; do
  show_menu
  read -p "Digite sua opção [1-2]: " option
  case $option in
    1) harden_ubuntu_debian ;;
    2) echo "Saindo..."; exit 0 ;;
    *) echo "Opção inválida, tente novamente." ;;
  esac
done