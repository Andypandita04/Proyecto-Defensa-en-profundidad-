#!/bin/bash

# instalar_clamav.sh
# Instala ClamAV, descarga la base de firmas e inicia los demonios.
#   Paso 1: instalar clamav y clamav-daemon
#   Paso 2: actualizar firmas con freshclam
#   Paso 3: iniciar clamd (escaneo) y freshclam (actualizacion automatica)


#   clamav        -> escaner (clamscan) y freshclam
#   clamav-daemon -> demonio clamd, atiende los escaneos (clamdscan)
apt update
apt install -y clamav clamav-daemon

# Se detiene el servicio freshclam para que no bloquee la ejecucion manual
systemctl stop clamav-freshclam 

# Actualiza firmas
sudo freshclam   

# Inica los demonios 
#  clamav-freshclam -> revisa y descarga firmas nuevas automaticamente
#  clamav-daemon    -> clamd, mantiene las firmas en memoria y atiende escaneos
sudo systemctl enable --now clamav-freshclam
enable --now clamav-daemon
