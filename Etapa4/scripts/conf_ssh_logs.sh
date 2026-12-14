#!/bin/bash

# Script para configurar el puerto 9898 para ssh
# sudo cat /etc/ssh/sshd_config | grep "#Port 22"
     # cambia el puerto en el archivo de conf de ssh
     sudo sed -i 's/#Port 22/Port 9898/'  /etc/ssh/sshd_config 
     # aplica cambios
     sudo sshd -t
     # reinica el servicio de ssh para confirmar cambios 
     sudo systemctl restart ssh


     # insatala rsyslog para registrar log e inicia el programa 
   sudo apt install -y rsyslog
   sudo systemctl restart rsyslog
   
   # ayuda a guardar los dentro de las subredes creadas en la mv
   sudo sysctl net.netfilter.nf_log_all_netns
   sudo sysctl -w net.netfilter.nf_log_all_netns=1

# Levantar sshd DENTRO del namespace vlanDMZ
# (systemctl solo arranca el sshd del host, no el de la VLAN)

# Crear el directorio que sshd necesita para separar privilegios;
# systemctl lo crea solo, pero al lanzarlo a mano hay que crearlo
ip netns exec vlanDMZ mkdir -p /run/sshd

# Lanzar el demonio sshd dentro de la DMZ; toma el Port 9898 de sshd_config
ip netns exec vlanDMZ /usr/sbin/sshd

# Verificar que sshd escucha en el puerto 9898 dentro de la DMZ
ip netns exec vlanDMZ ss -tlnp | grep sshd
