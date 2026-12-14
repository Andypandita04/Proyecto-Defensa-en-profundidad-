#!/bin/bash

#instalar fail2ban
sudo apt install fail2ban

# lo inicializa en el sistem
sudo systemctl enable --now fail2ban

# Compruebo su estado
systemctl status fail2ban

# muevo el archivo de configuracion a 
sudo cp jail.local /etc/fail2ban/

sudo fail2ban-client -t          # valida la sintaxis
sudo systemctl restart fail2ban  # reinicia el sistema 
sudo fail2ban-client status      # debe listar las  jails
sudo fail2ban-client status recidive
