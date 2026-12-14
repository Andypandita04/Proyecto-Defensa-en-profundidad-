#!/bin/bash
# reset_total.sh | Borra TODA la configuracion del laboratorio (Etapa 4) y deja Kali limpio
# Uso: sudo ./reset_total.sh            (limpieza normal)
#      sudo ./reset_total.sh --purge    (ademas desinstala fail2ban y borra logs de ufw)

if [ "$EUID" -ne 0 ]; then
    echo "Ejecuta con sudo: sudo $0"
    exit 1
fi

PURGE=0
[ "$1" == "--purge" ] && PURGE=1

NAMESPACES=$(ip netns list | awk '{print $1}' | grep '^vlan')   # incluye restos como "vlan2sudo"

echo "[1/8] Deteniendo fail2ban..."
for ns in $NAMESPACES; do
    ip netns exec "$ns" fail2ban-client stop 2>/dev/null
done
fail2ban-client stop 2>/dev/null
pkill -f fail2ban-server 2>/dev/null
rm -f /var/run/fail2ban/fail2ban.sock /var/run/fail2ban/fail2ban.pid
rm -f /etc/fail2ban/jail.local

echo "[2/8] Deteniendo Apache y cualquier proceso dentro de los namespaces..."
for ns in $NAMESPACES; do
    ip netns exec "$ns" apache2ctl -k stop 2>/dev/null
done
sleep 1
for ns in $NAMESPACES; do
    PIDS=$(ip netns pids "$ns" 2>/dev/null)
    [ -n "$PIDS" ] && kill -9 $PIDS 2>/dev/null     # sshd manual, apache, fail2ban, shells...
done
rm -f /var/run/apache2/apache2.pid

echo "[3/8] Vaciando iptables dentro de cada namespace..."
for ns in $NAMESPACES; do
    ip netns exec "$ns" bash -c '
        iptables -P INPUT ACCEPT; iptables -P OUTPUT ACCEPT; iptables -P FORWARD ACCEPT
        iptables -F; iptables -X; iptables -t nat -F; iptables -t mangle -F
        ip6tables -P INPUT ACCEPT; ip6tables -P OUTPUT ACCEPT; ip6tables -P FORWARD ACCEPT
        ip6tables -F; ip6tables -X
    ' 2>/dev/null
done

echo "[4/8] Restaurando UFW (archivos de /etc/ufw son GLOBALES)..."
ufw --force disable
ufw --force reset
ufw default deny incoming
ufw default allow outgoing      # valor por defecto original
ufw logging low
rm -f /etc/ufw/*.rules.2026* /etc/ufw/*.rules.2027* 2>/dev/null   # respaldos creados por cada reset
ufw --force disable             # en Kali viene desactivado por defecto

echo "[5/8] Eliminando namespaces e interfaces virtuales..."
for ns in $NAMESPACES; do
    ip netns del "$ns" 2>/dev/null
done
for br in br-admin br-dmz br-dmzres; do
    ip link del "$br" 2>/dev/null
done
for v in veth-admin veth-dmz veth-dmzres; do
    ip link del "$v" 2>/dev/null
done

echo "[6/8] Restaurando SSH al puerto 22..."
sed -i 's/^Port 9898/#Port 22/' /etc/ssh/sshd_config
sshd -t && systemctl restart ssh
# (si sshd se lanzo a mano en el namespace, ya se mato en el paso 2)

echo "[7/8] Restaurando sysctl y logs..."
sysctl -w net.ipv4.ip_forward=0 > /dev/null
sysctl -w net.netfilter.nf_log_all_netns=0 > /dev/null 2>&1
if [ $PURGE -eq 1 ]; then
    rm -f /var/log/ufw.log
    apt purge -y fail2ban > /dev/null 2>&1
fi
systemctl restart rsyslog 2>/dev/null

echo "[8/8] Verificacion:"
echo "--- namespaces (debe estar vacio) ---";  ip netns list
echo "--- interfaces br-/veth- (debe estar vacio) ---"; ip -br link | grep -E 'br-|veth'
echo "--- ufw ---";  ufw status
echo "--- sshd ---"; ss -tlnp | grep sshd
echo "--- procesos fail2ban/apache (debe estar vacio) ---"; pgrep -a -f 'fail2ban|apache2'
echo "Limpieza completa. Puedes volver a correr conf_vlans.sh desde cero."
