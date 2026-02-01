# Adiciona a chave GPG
 curl https://packages.fluentbit.io/fluentbit.key | sudo gpg --dearmor -o /usr/share/keyrings/fluentbit.gpg

# Adiciona o repositório (ajuste para sua versão do Debian/Ubuntu)
 echo "deb [signed-by=/usr/share/keyrings/fluentbit.gpg] https://packages.fluentbit.io/ubuntu/$(lsb_release -cs) $(lsb_release -cs) main" \
   | sudo tee /etc/apt/sources.list.d/fluent-bit.list

# Atualiza lista de pacotes
 sudo apt-get update

 # Instala o Fluent Bit
 sudo apt-get install fluent-bit -y