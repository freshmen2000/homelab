#!/bin/bash
# Собирает конфиги с серверов homelab в этот репозиторий — без секретов.
# Запуск на devbox из корня репозитория:  ./collect.sh && git status
set -euo pipefail
cd "$(dirname "$0")"

PVE=root@192.168.0.200     # Proxmox
GW=root@192.168.0.3        # LXC 110 (sing-box + keepalived)
VPS=vagan@213.193.199.84   # Fornex NL

mkdir -p proxmox/keepalived proxmox/nvidia proxmox/cron gateway/keepalived vps/watchdog vps/ssh \
         devbox/systemd devbox/netplan monitoring

echo ">>> Proxmox"
scp -q "$PVE:/etc/keepalived/keepalived.conf" proxmox/keepalived/
scp -q "$PVE:/usr/local/sbin/gw-failover.sh" "$PVE:/etc/sysctl.d/99-gw-failover.conf" proxmox/keepalived/
scp -q "$PVE:/etc/cron.d/gw-watchdog" proxmox/cron/
scp -q "$PVE:/etc/modprobe.d/blacklist-nouveau.conf" "$PVE:/etc/modules-load.d/nvidia.conf" \
       "$PVE:/etc/udev/rules.d/70-nvidia.rules" proxmox/nvidia/
ssh "$PVE" 'for id in 110 120; do echo "### pct config $id"; pct config $id; echo; done' > proxmox/lxc-configs.txt

echo ">>> gw"
scp -q "$GW:/etc/keepalived/keepalived.conf" gateway/keepalived/

echo ">>> VPS"
scp -q "$VPS:/usr/local/bin/home-watchdog.sh" "$VPS:/etc/systemd/system/home-watchdog.service" \
       "$VPS:/etc/systemd/system/home-watchdog.timer" vps/watchdog/
scp -q "$VPS:/etc/ssh/sshd_config.d/20-tunnel.conf" vps/ssh/
scp -q "$VPS:/etc/ssh/sshd_config.d/00-hardening.conf" vps/ssh/ 2>/dev/null || echo "   (00-hardening.conf не читается без sudo — пропущен)"

echo ">>> devbox"
cp /etc/systemd/system/vps-tunnel.service devbox/systemd/
sudo cat /etc/netplan/99-direct-route.yaml > devbox/netplan/99-direct-route.yaml
cp ~/monitoring/docker-compose.yml monitoring/

echo ">>> Убираю секреты"
sed -i -E 's/(auth_pass)[[:space:]]+[^[:space:]]+/\1 CHANGE_ME/' proxmox/keepalived/keepalived.conf gateway/keepalived/keepalived.conf
sed -i -E '/^(net[0-9]+|hwaddr)/s/hwaddr=[0-9A-Fa-f:]+/hwaddr=XX:XX:XX:XX:XX:XX/' proxmox/lxc-configs.txt

echo ">>> Проверка: не осталось ли похожего на секреты"
if grep -rnEi '(token|passw|secret|private|uuid)[^ ]*[=:][[:space:]]*[A-Za-z0-9+/_-]{12,}' \
     proxmox gateway/keepalived vps devbox monitoring; then
    echo "!!! Найдено что-то похожее на секрет — проверьте строки выше перед коммитом"; exit 1
fi
echo "Готово. Дальше: git add -A && git status"
