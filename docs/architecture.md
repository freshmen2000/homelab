# Архитектура homelab

```
                 Интернет (МТС)                         VPS Fornex NL 213.193.199.84
                      │                                  ├─ Xray VLESS+Reality :443 (AdGuard DNS, блок рекламы)
              TP-Link Archer C86 192.168.0.1             ├─ tunnel: приём обратного SSH (только localhost:2222)
              DHCP: шлюз и DNS = 192.168.0.2             └─ home-watchdog: «дом недоступен» → Telegram
                      │
        ┌─────────────┴──────────────── 192.168.0.0/24 ─────────────────────────────┐
        │                                                                            │
  Proxmox VE 9.3 192.168.0.200 (Ryzen 5 5600X, 32 ГБ, RTX 3060 12 ГБ)                 │
   ├─ LXC 110 gw       192.168.0.3 (+ плавающий 192.168.0.2, keepalived MASTER)        │
   │    sing-box: заблокированные сайты → VLESS на VPS, остальное напрямую            │
   ├─ keepalived BACKUP на хосте: при падении gw забирает 192.168.0.2 (напрямую)       │
   ├─ VM 100 devbox    192.168.0.128 (Docker: бот КиноКот, Uptime Kuma; OpenTofu, Ansible)
   │    интернет напрямую через роутер; autossh -R 2222 на VPS (доступ из офиса)       │
   ├─ VM 201–203 k3s   192.168.0.201–203                                               │
   └─ LXC 120 ollama   192.168.0.5 (RTX 3060: Ollama qwen3:8b :11434, vision SigLIP+InsightFace :8000)
```

| Узел | Роль | Где конфиги |
|---|---|---|
| Proxmox | гипервизор, резерв шлюза, драйвер NVIDIA | `proxmox/` |
| gw (LXC 110) | шлюз для всего дома | `gateway/` |
| devbox (VM 100) | рабочее место, Docker-сервисы, туннель | `devbox/`, `monitoring/` |
| k3s (VM 201–203) | кластер Kubernetes | `terraform/`, `ansible/` |
| ollama (LXC 120) | LLM и компьютерное зрение на GPU | `proxmox/lxc-configs.txt`, [gpu.md](gpu.md) |
| VPS | выход в интернет, приём туннеля, внешний сторож | `vps/` |

Подробнее: [отказоустойчивость шлюза](failover.md) · [мониторинг](monitoring.md) · [GPU и локальные модели](gpu.md)
