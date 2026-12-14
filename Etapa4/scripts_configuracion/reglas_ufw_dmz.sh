#!/bin/bash
# reglas_ufw_dmz.sh | MV WEB (DMZ 192.168.21.0/24) 

ADMIN_NET="192.168.1.0/24"     #  VLAN admin
DMZR_NET="192.168.22.0/24"     # VLAN DMZ (vlan actual)
BD_IP="192.168.22.10"          # ip de la base de datos
SYSLOG_IP="192.168.22.20"      # ip del servidor sislog
BD_PORT="3306"                 # puerto base de datos

sudo ufw --force reset
sudo ufw default deny incoming  #Bloqueo todo trafico de entrada
sudo ufw default deny outgoing  #Bloque todo trafico de salida  

# ENTRADA
sudo ufw allow in proto tcp to any port 80,443 comment 'Web desde cualquier host'
sudo ufw allow from $ADMIN_NET to any port 9898 proto tcp comment 'Permitir la administracion del dispo desde la vlan de admin'

# SALIDA hacia la DMZ restringida 
sudo ufw allow out to $BD_IP port $BD_PORT proto tcp comment 'WEB -> BD'
sudo ufw allow out to $SYSLOG_IP port 514  comment 'WEB -> Syslog'

# SALIDA A la zona segura 
sudo ufw deny out to 192.168.0.0/16  comment 'Bloqueo de conexiones la red Interna'


# SALIDA a Internet: DNS y actualizaciones
sudo ufw allow out 53 comment 'DNS'
sudo ufw allow out proto tcp to any port 80,443 comment 'Updates'

sudo ufw logging medium
sudo ufw --force enable
sudo ufw status numbered
sudo iptables -L -n -v
