#!/bin/bash

#Script para levantar servicio de fail2ban

#Moverl el archivo de configuracion 
cp jail.local /etc/fail2ban/

# Levantar servicio en vlan
 ip netns exec vlanDMZ fail2ban-server -b

#Corroborar estado del servicio 
 ip netns exec vlanDMZ fail2ban-client status
