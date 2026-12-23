#!/bin/bash
# Ejecutar DENTRO de PressGuard, con red conectada.
f=0
t(){ if eval "$2" >/dev/null 2>&1; then echo "OK    $1"; else echo "FALLA $1"; f=1; fi; }
t "Hay red (requisito)"       'ip route | grep -q default'
t "Firewall activo"           'systemctl is-active nftables'
t "HTTPS directo bloqueado"   '! curl -s --noproxy "*" --max-time 8 https://1.1.1.1'
t "IPv6 directo bloqueado"    '! curl -6 -s --max-time 8 "https://[2606:4700:4700::1111]"'
t "DNS directo bloqueado"     '! getent hosts debian.org'
t "Salida por Tor"            'curl -s --max-time 30 --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip | grep -q "\"IsTor\":true"'
t "Sin swap"                  '[ -z "$(swapon --show --noheadings)" ]'
t "Sin journal en disco"      '! ls /var/log/journal/*/*.journal'
t "Sin sudo sin clave"        '! sudo -n true'
for d in /sys/block/{sd,nvme,mmcblk}*; do
  [[ -e $d && $(readlink -f $d) != */usb* ]] && t "Solo lectura: ${d##*/}" "grep -qx 1 $d/ro"
done
exit $f
