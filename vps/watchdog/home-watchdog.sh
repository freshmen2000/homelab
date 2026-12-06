#!/bin/bash
# Проверяет обратный SSH-туннель из дома (127.0.0.1:2222) и пишет в Telegram при смене состояния
set -u
source /etc/home-watchdog.env        # TG_TOKEN, TG_CHAT
DIR=/var/lib/home-watchdog; mkdir -p "$DIR"
THRESHOLD=3                          # 3 неудачи подряд ≈ 6 минут

banner=$(timeout 10 bash -c 'exec 3<>/dev/tcp/127.0.0.1/2222 && head -c 4 <&3' 2>/dev/null)
prev=$(cat "$DIR/state" 2>/dev/null || echo up)
fails=$(cat "$DIR/fails" 2>/dev/null || echo 0)
now=$(TZ=Europe/Moscow date '+%d.%m %H:%M')

send() {
  curl -sf -m 20 -o /dev/null "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TG_CHAT}" --data-urlencode "text=$1"
}

if [[ "$banner" == SSH-* ]]; then
  echo 0 > "$DIR/fails"
  if [[ "$prev" == down ]]; then
    send "✅ Дом снова на связи (туннель devbox жив) — $now" && echo up > "$DIR/state"
  fi
else
  fails=$((fails+1)); echo "$fails" > "$DIR/fails"
  if [[ "$prev" == up && $fails -ge $THRESHOLD ]]; then
    send "🔴 Дом недоступен: туннель devbox молчит ~$((fails*2)) мин. Нет света или интернета? — $now" \
      && echo down > "$DIR/state"
  fi
fi
