# Cómo replicar la ejecución del proyecto


Este documento explica cómo reproducir la implementación completa paso a paso.

## Requisitos previos

- Equipo con Linux (el proyecto se desarrolló en Kali) y permisos de `sudo`.
- Conexión a Internet en la primera ejecución (instalación de paquetes y
  actualización de firmas del antivirus).
- **Todos los scripts y documentos del proyecto deben estar en una misma carpeta.**
  Los scripts se ejecutan desde esa carpeta y se apoyan en los archivos que hay en ella.

## Preparación

1. Copia todos los scripts (`.sh`) y los documentos del proyecto a una sola carpeta,
   por ejemplo `~/proyecto_seguridad/`.
2. Entra a la carpeta y da permisos de ejecución:

```bash
cd ~/proyecto_seguridad
chmod +x *.sh
```

## Orden de ejecución

**Es importante respetar este orden**, porque cada paso depende del anterior
(las VLAN deben existir antes del firewall, y el firewall antes de Fail2ban).

| Paso | Script | Dónde se ejecuta | Qué hace |
|---|---|---|---|
| 1 | `sudo ./conf_vlans.sh` | Host | Crea las VLAN / network namespaces de las zonas (vlanAdmin, vlanDMZ, etc.) |
| 2 | `sudo ./conf_ssh_logs.sh` | Host | Configura SSH y el registro de logs (rsyslog) |
| 3 | `./reglas_ufw_dmz.sh` | **Dentro de `vlanDMZ`** | Aplica las reglas de ufw de la DMZ (deny por defecto y filtrado por zonas) |
| 4 | `./s_fail2ban_vlanDMZ.sh` | Host | Levanta Fail2ban dentro del namespace `vlanDMZ` |
| 5 | `sudo ./1er_scanero_calmAV.sh` | Host | Primer escaneo con ClamAV |
| 6 | `sudo ./escaneos_diarios_CalmAV.sh` | Host | Programa los escaneos diarios de ClamAV |

### Paso 1. Crear las VLAN

```bash
sudo ./conf_vlans.sh
```

### Paso 2. Configurar SSH y logs

```bash
sudo ./conf_ssh_logs.sh
```

### Paso 3. Reglas de ufw dentro de `vlanDMZ`

Este script **debe ejecutarse dentro del namespace**, no desde el host:

```bash
sudo ip netns exec vlanDMZ bash    # abre una shell dentro de vlanDMZ
./reglas_ufw_dmz.sh
exit                               # regresa al host
```

### Paso 4. Fail2ban (desde el host)

```bash
./s_fail2ban_vlanDMZ.sh
```

### Paso 5. Primer escaneo de ClamAV

```bash
sudo ./1er_scanero_calmAV.sh
```

### Paso 6. Escaneos diarios de ClamAV

```bash
sudo ./escaneos_diarios_CalmAV.sh
```

## Verificación rápida

Al terminar, comprueba que cada capa quedó activa:

```bash
sudo ip netns exec vlanDMZ ufw status verbose   # reglas de la DMZ
sudo fail2ban-client status                      # jails activas
sudo systemctl status clamav-daemon              # antivirus
```

## Notas

- Si un script marca `Permission denied`, revisa que tenga permisos de ejecución
  (`chmod +x`) y que lo estés corriendo desde la carpeta del proyecto.
- Si repites la ejecución desde cero, vuelve a seguir el orden desde el paso 1.
- Proyecto académico con fines educativos; las pruebas se realizaron en un entorno
  virtual controlado.
