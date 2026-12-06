#!/bin/bash
# keepalived передаёт состояние в $3: MASTER | BACKUP | FAULT
nft delete table ip gwfailover 2>/dev/null
if [ "$3" = MASTER ]; then
  nft -f - <<'NFT'
table ip gwfailover {
  chain pre {
    type nat hook prerouting priority dstnat;
    ip daddr 192.168.0.2 udp dport 53 dnat to 77.88.8.8
    ip daddr 192.168.0.2 tcp dport 53 dnat to 77.88.8.8
  }
  chain post {
    type nat hook postrouting priority srcnat;
    ct status dnat ip daddr 77.88.8.8 masquerade
  }
}
NFT
  logger -t gw-failover "РЕЗЕРВ ВКЛЮЧЁН: Proxmox держит 192.168.0.2, интернет напрямую"
else
  logger -t gw-failover "резерв выключен ($3), шлюз — gw"
fi
