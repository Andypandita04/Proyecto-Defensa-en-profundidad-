# Proyecto Defensa en profundidad para  Pyme


Proyecto final de **Seguridad Perimetral** (Ciencias de la Computación, Ciencias-UNAM, semestre 2027-1).
Autor: Andrea Valeria Figueroa Barrientos

## Descripción

Diseño e implementación del modelo de **defensa en profundidad** aplicado a una
Pyme ficticia (venta en línea de artículos para el hogar).

## Etapas del proyecto

El proyecto completo se compone de **5 etapas**. En esta entrega se implementaron **2**:

| # | Etapa | Contenido solicitado | Estado |
|---|---|---|---|
| 1 | Controles administrativos (ISOs) | Esquema de controles según estándares ISO y análisis de riesgos (spam y phishing, virus por adjuntos, contraseñas débiles) | No implementada |
| 2 | Perímetro físico / lógico | Firewall perimetral: 20 segmentos LAN, DMZ y DMZ restringida, VPN, NAT, logs de la DMZ, contención de amenazas | No implementada |
| 3 | Red interna LAN | VLAN, control de aplicación, QoS, detección y monitoreo de tráfico | No implementada |
| 4 | Equipos locales | Firewall local (iptables/ufw), antivirus, Fail2ban y otras herramientas de seguridad | ✅ Implementada |
| 5 | Aplicación y datos | Procesos Bash para detectar, identificar y contener amenazas contra los sistemas de información, almacenamiento y tránsito (basado en OWASP) | ✅ Implementada |
 
## Topología y zonas

| Zona | Rango | Servicios |
|---|---|---|
| LAN (zona segura) | 192.168.1.0/24 a 192.168.20.0/24 | Usuarios y administración |
| DMZ | 192.168.21.0/24 | Servidor WEB (Apache) y SMTP |
| DMZ restringida | 192.168.22.0/24 | Base de datos, Syslog y DHCP |
| WAN (zona insegura) | 0.0.0.0 | Internet |
