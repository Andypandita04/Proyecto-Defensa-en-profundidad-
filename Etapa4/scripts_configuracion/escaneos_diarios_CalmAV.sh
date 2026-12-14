#!/bin/bash


# Script para configurar los demonios de CalmAV
# Es decir, vamos configurar un escaneo diario 
# Como parte del ejercicio  de escaneo,
# CalmAV  pasa los archivo infectadosa un zona de cuarentena
#  -->   /var/quarantine
#  Y hace registro de esto en :
#  -->   /var/log/clamav/escaneo-www.log /var/www
#

# Movemos los archivos de configuracion a etc
cp clamscan-www.service /etc/systemd/system/
cp clamscan-www.timer /etc/systemd/system/


# Lo activamos :
#
sudo mkdir -p /var/quarantine
sudo systemctl daemon-reload
sudo systemctl enable --now clamscan-www.timer
systemctl list-timers | grep clamscan


# Asignamos permisos restricctivos  a quarentine
	 chmod 700 /var/quarentine
