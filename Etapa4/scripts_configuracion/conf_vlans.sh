#!/bin/bash
# Limpieza preventiva
ip netns del vlanAdmin 2>/dev/null
ip netns del vlanDMZ 2>/dev/null
ip netns del vlanDMZres 2>/dev/null
ip link del br-admin 2>/dev/null
ip link del br-dmz 2>/dev/null
ip link del br-dmzres 2>/dev/null

# Crear namespaces (VLANs)
ip netns add vlanAdmin
ip netns add vlanDMZ
ip netns add vlanDMZres

# Crear y conectar interfaces virtuales
ip link add veth-admin type veth peer name br-admin
ip link add veth-dmz type veth peer name br-dmz
ip link add veth-dmzres type veth peer name br-dmzres

ip link set veth-admin netns vlanAdmin
ip link set veth-dmz netns vlanDMZ
ip link set veth-dmzres netns vlanDMZres

# Configurar gateways en Kali
ip addr add 192.168.1.254/24 dev br-admin && ip link set br-admin up
ip addr add 192.168.21.254/24 dev br-dmz && ip link set br-dmz up
ip addr add 192.168.22.254/24 dev br-dmzres && ip link set br-dmzres up

# Configurar vlanAdmin
ip netns exec vlanAdmin ip addr add 192.168.1.1/24 dev veth-admin
ip netns exec vlanAdmin ip link set veth-admin up
ip netns exec vlanAdmin ip link set lo up
ip netns exec vlanAdmin ip route add default via 192.168.1.254

# Configurar vlanDMZ + Apache
ip netns exec vlanDMZ ip addr add 192.168.21.1/24 dev veth-dmz
ip netns exec vlanDMZ ip link set veth-dmz up
ip netns exec vlanDMZ ip link set lo up
ip netns exec vlanDMZ ip route add default via 192.168.21.254
ip netns exec vlanDMZ apache2ctl -k start 2>/dev/null

# Configurar vlanDMZres
ip netns exec vlanDMZres ip addr add 192.168.22.1/24 dev veth-dmzres
ip netns exec vlanDMZres ip link set veth-dmzres up
ip netns exec vlanDMZres ip link set lo up
ip netns exec vlanDMZres ip route add default via 192.168.22.254

# Activar enrutamiento IP
sysctl -w net.ipv4.ip_forward=1 > /dev/null
echo "Laboratorio VLAN y Apache listos."

